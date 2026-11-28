import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../models/mountain.dart';
import '../data/mountain_data.dart';
import '../data/checklist_data.dart';

const Color forest = Color(0xFF245C43);
const Color darkGreen = Color(0xFF173D2E);
const Color cream = Color(0xFFF5F6F0);
const Color muted = Color(0xFF78847B);

String rupiah(int value) {
  final text = value.toString();
  final result = StringBuffer();

  for (int i = 0; i < text.length; i++) {
    result.write(text[i]);
    final remaining = text.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) {
      result.write('.');
    }
  }

  return 'Rp${result.toString()}';
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  String searchText = '';
  String selectedDifficulty = 'Semua';
  String hikingStyle = 'Tektok';
  String transportType = 'Umum';
  String originCity = 'Bandung, Jawa Barat';
  String dayType = 'Weekday';

  Mountain selectedMountain = mountainList.first;

  DateTime selectedDate = DateTime.now();

  int mealBudget = 100000;
  int extraBudget = 30000;

  final Set<String> favorites = {};
  final Set<String> completedChecklist = {};

  final List<String> difficulties = [
    'Semua',
    'Mudah',
    'Menengah',
    'Sulit',
  ];

  final List<String> styles = [
    'Tektok',
    'Camping 1 Malam',
    'Camping 2 Malam',
    'Ekspedisi 3 Hari',
  ];

  List<Mountain> get filteredMountains {
    return mountainList.where((mountain) {
      final matchesSearch =
          mountain.name.toLowerCase().contains(searchText.toLowerCase()) ||
          mountain.location.toLowerCase().contains(searchText.toLowerCase());

      final matchesDifficulty = selectedDifficulty == 'Semua' ||
          mountain.difficulty == selectedDifficulty;

      return matchesSearch && matchesDifficulty;
    }).toList();
  }

  int get ticketFee {
    return dayType == 'Weekend'
        ? selectedMountain.weekendFee
        : selectedMountain.weekdayFee;
  }

  int get campingCost {
    if (hikingStyle == 'Tektok') return 0;

    if (hikingStyle == 'Camping 1 Malam') {
      return selectedMountain.campingFee;
    }

    if (hikingStyle == 'Camping 2 Malam') {
      return selectedMountain.campingFee * 2;
    }

    return selectedMountain.campingFee * 3;
  }

  // Koordinat kota asal untuk simulasi jarak perjalanan.
  // Jarak jalan diperkirakan dari jarak garis lurus dikalikan faktor 1,35.
  static const Map<String, List<double>> originCoordinates = {
    'Bandung, Jawa Barat': [-6.9175, 107.6191],
    'Jakarta, DKI Jakarta': [-6.2088, 106.8456],
    'Bekasi, Jawa Barat': [-6.2383, 106.9756],
    'Bogor, Jawa Barat': [-6.5971, 106.8060],
    'Cirebon, Jawa Barat': [-6.7320, 108.5520],
    'Tasikmalaya, Jawa Barat': [-7.3274, 108.2207],
    'Semarang, Jawa Tengah': [-6.9667, 110.4167],
    'Yogyakarta, DI Yogyakarta': [-7.7956, 110.3695],
    'Surakarta, Jawa Tengah': [-7.5755, 110.8243],
    'Surabaya, Jawa Timur': [-7.2575, 112.7521],
  };

  // Titik perkiraan basecamp untuk setiap destinasi di aplikasi.
  static const Map<String, List<double>> basecampCoordinates = {
    'Gunung Gede': [-6.7350, 107.0060],
    'Gunung Sindoro': [-7.3403, 110.0321],
    'Gunung Rinjani': [-8.3660, 116.5330],
    'Gunung Semeru': [-8.0120, 112.9400],
    'Gunung Prau': [-7.2090, 109.9100],
    'Gunung Bromo': [-7.9420, 112.9530],
    'Gunung Kerinci': [-1.7500, 101.2600],
    'Gunung Merbabu': [-7.4550, 110.4500],
  };

  double _toRadians(double degree) => degree * math.pi / 180;

  double _haversineKm(List<double> from, List<double> to) {
    const earthRadiusKm = 6371.0;
    final lat1 = _toRadians(from[0]);
    final lon1 = _toRadians(from[1]);
    final lat2 = _toRadians(to[0]);
    final lon2 = _toRadians(to[1]);
    final dLat = lat2 - lat1;
    final dLon = lon2 - lon1;

    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.pow(math.sin(dLon / 2), 2);

    final boundedA = a.clamp(0.0, 1.0);
    return earthRadiusKm * 2 * math.asin(math.sqrt(boundedA));
  }

  double get oneWayDistanceKm {
    final origin = originCoordinates[originCity]!;
    final destination =
        basecampCoordinates[selectedMountain.name] ??
        basecampCoordinates.entries.first.value;

    // Faktor 1,35 digunakan sebagai pendekatan panjang jalan dari jarak lurus.
    return _haversineKm(origin, destination) * 1.35;
  }

  int get transportCost {
    final roundTripKm = oneWayDistanceKm * 2;

    if (transportType == 'Umum') {
      // Per orang: perkiraan tarif perjalanan antarkota + sambungan lokal,
      // dihitung pulang-pergi.
      return (roundTripKm * 400 + 100000).round();
    }

    // Per kendaraan: perkiraan BBM dan tol pulang-pergi.
    return (roundTripKm * 2200).round();
  }

  int get totalBudget {
    return ticketFee +
        campingCost +
        transportCost +
        mealBudget +
        extraBudget;
  }

  List<String> get currentChecklist {
    return hikingChecklist[hikingStyle] ?? [];
  }

  @override
  void initState() {
    super.initState();
    selectedMountain = mountainList.first;
    dayType = _getDayType(selectedDate);
  }

  String _getDayType(DateTime date) {
    return date.weekday == DateTime.saturday ||
            date.weekday == DateTime.sunday
        ? 'Weekend'
        : 'Weekday';
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void toggleFavorite(Mountain mountain) {
    setState(() {
      if (favorites.contains(mountain.name)) {
        favorites.remove(mountain.name);
      } else {
        favorites.add(mountain.name);
      }
    });
  }

  void showMountainDetail(Mountain mountain) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.78,
          decoration: const BoxDecoration(
            color: cream,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(26),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(22),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: mountainImage(
                        mountain.image,
                        height: 190,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      mountain.name,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: forest,
                          size: 18,
                        ),
                        const SizedBox(width: 5),
                        Expanded(child: Text(mountain.location)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        infoPill(mountain.height, Icons.terrain),
                        infoPill(
                          mountain.difficulty,
                          Icons.trending_up,
                        ),
                        infoPill(
                          mountain.rating.toString(),
                          Icons.star,
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Alamat Basecamp',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      mountain.address,
                      style: const TextStyle(
                        color: muted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Pilihan Jalur Pendakian',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: darkGreen,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...mountain.routes.map((route) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              route.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              route.description,
                              style: const TextStyle(
                                color: muted,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  color: forest,
                                  size: 17,
                                ),
                                const SizedBox(width: 5),
                                Text(route.duration),
                                const Spacer(),
                                Text(
                                  route.difficulty,
                                  style: const TextStyle(
                                    color: forest,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    const Text(
                      'Durasi merupakan perkiraan perjalanan dari basecamp menuju area puncak dan dapat berubah sesuai kondisi jalur serta kemampuan pendaki.',
                      style: TextStyle(
                        fontSize: 12,
                        color: muted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void updateSelectedDate(DateTime date) {
    setState(() {
      selectedDate = date;
      dayType = _getDayType(date);
    });
  }

  Future<void> chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      helpText: 'Pilih tanggal pendakian',
    );

    if (date != null) {
      updateSelectedDate(date);
    }
  }

  void selectMountainForBudget(Mountain mountain) {
    setState(() {
      selectedMountain = mountain;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1250),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildHeader(),
                    const SizedBox(height: 24),
                    buildHero(),
                    const SizedBox(height: 30),
                    buildMountainSection(),
                    const SizedBox(height: 35),
                    buildChecklistSection(),
                    const SizedBox(height: 35),
                    buildBudgetSection(),
                    const SizedBox(height: 35),
                    buildFooter(),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

Widget buildHeader() {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Image.asset(
        'assets/images/logo.png',
        width: 190,
        height: 90,
        fit: BoxFit.contain,
        alignment: Alignment.centerLeft,
      ),
      const SizedBox(width: 18),
      const Expanded(
        child: Text(
          'TEMUKAN PUNCAK, CIPTAKAN CERITA',
          style: TextStyle(
            fontSize: 15,
            color: forest,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
            height: 1.4,
          ),
        ),
      ),
      IconButton(
        tooltip: 'Favorit',
        onPressed: () {
          setState(() {
            selectedDifficulty = 'Semua';
            searchText = '';
            searchController.clear();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Gunung favorit: ${favorites.length}',
              ),
            ),
          );
        },
        icon: const Icon(
          Icons.favorite,
          color: forest,
          size: 25,
        ),
      ),
    ],
  );
}

  Widget buildHero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(23),
      child: Stack(
        children: [
          SizedBox(
            height: 316,
            width: double.infinity,
            child: Image.asset(
              'assets/images/hero_mountain.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: forest,
                  child: const Icon(
                    Icons.landscape,
                    color: Colors.white,
                    size: 90,
                  ),
                );
              },
            ),
          ),
          Container(
            height: 316,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  const Color(0xFF064E3B).withValues(alpha: 0.95),
                  const Color(0xFF064E3B).withValues(alpha: 0.70),
                  const Color(0xFF064E3B).withValues(alpha: 0.20),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.35, 0.65, 1.0],
              ),
            ),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'HELLO, ADVENTURER! 👋',
                    style: TextStyle(
                      color: Color(0xFF65D6A7),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Petualanganmu\nDimulai Di Sini.',
                    style: TextStyle(
                      fontSize: 38,
                      height: 1.12,
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Pilih gunung, rencanakan perjalanan,\ndan siapkan petualanganmu!',
                    style: TextStyle(
                      color: Colors.white,
                      height: 1.5,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    height: 48,
                    constraints: const BoxConstraints(maxWidth: 480),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) {
                        setState(() {
                          searchText = value;
                        });
                      },
                      decoration: const InputDecoration(
                        hintText: 'Cari nama gunung atau lokasi...',
                        prefixIcon: Icon(
                          Icons.search,
                          color: forest,
                        ),
                        suffixIcon: Icon(
                          Icons.arrow_forward,
                          color: forest,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMountainSection() {
    final mountains = filteredMountains;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        sectionHeading(
          'Jelajahi Gunung',
          'Temukan destinasi pendakian favoritmu.',
        ),
        const SizedBox(height: 17),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: difficulties.map((difficulty) {
            final selected = selectedDifficulty == difficulty;

            return ChoiceChip(
              label: Text(difficulty),
              selected: selected,
              selectedColor: forest,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                color: selected ? Colors.white : darkGreen,
                fontWeight: FontWeight.w600,
              ),
              onSelected: (_) {
                setState(() {
                  selectedDifficulty = difficulty;
                });
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        if (mountains.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text('Gunung tidak ditemukan.'),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              int columns = 1;

              if (constraints.maxWidth >= 950) {
                columns = 3;
              } else if (constraints.maxWidth >= 600) {
                columns = 2;
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: mountains.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  mainAxisExtent: 315,
                ),
                itemBuilder: (context, index) {
                  final mountain = mountains[index];

                  return mountainCard(mountain);
                },
              );
            },
          ),
      ],
    );
  }

  Widget mountainCard(Mountain mountain) {
    final isFavorite = favorites.contains(mountain.name);

    return InkWell(
      onTap: () => showMountainDetail(mountain),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.045),
              blurRadius: 13,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(18),
                  ),
                  child: mountainImage(
                    mountain.image,
                    height: 165,
                  ),
                ),
                Positioned(
                  top: 11,
                  left: 11,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: forest,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      mountain.difficulty,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 7,
                  right: 7,
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: Colors.white,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      onPressed: () => toggleFavorite(mountain),
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isFavorite ? Colors.red : forest,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mountain.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: muted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          mountain.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.terrain,
                        size: 15,
                        color: forest,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        mountain.height,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.star,
                        color: Color(0xFFFFB52E),
                        size: 16,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        mountain.rating.toString(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Text(
                        'Lihat detail jalur',
                        style: TextStyle(
                          color: forest,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      Spacer(),
                      Icon(
                        Icons.arrow_forward,
                        size: 17,
                        color: forest,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildChecklistSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(
            'Checklist Perlengkapan',
            'Sesuaikan perlengkapan dengan gaya pendakianmu.',
          ),
          const SizedBox(height: 17),
          const Text(
            'Pilih Gaya Pendakian',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: styles.map((style) {
              final selected = hikingStyle == style;

              return ChoiceChip(
                label: Text(style),
                selected: selected,
                selectedColor: forest,
                backgroundColor: cream,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : darkGreen,
                  fontSize: 12,
                ),
                onSelected: (_) {
                  setState(() {
                    hikingStyle = style;
                    completedChecklist.clear();
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar barang yang perlu dibawa',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              Text(
                '${completedChecklist.length}/${currentChecklist.length}',
                style: const TextStyle(
                  color: forest,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 7,
              value: currentChecklist.isEmpty
                  ? 0
                  : completedChecklist.length / currentChecklist.length,
              backgroundColor: cream,
              color: forest,
            ),
          ),
          const SizedBox(height: 10),
          ...currentChecklist.map((item) {
            final checked = completedChecklist.contains(item);

            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: forest,
              title: Text(
                item,
                style: TextStyle(
                  fontSize: 13,
                  decoration: checked
                      ? TextDecoration.lineThrough
                      : TextDecoration.none,
                  color: checked ? muted : darkGreen,
                ),
              ),
              value: checked,
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    completedChecklist.add(item);
                  } else {
                    completedChecklist.remove(item);
                  }
                });
              },
            );
          }),
          const SizedBox(height: 5),
          TextButton.icon(
            onPressed: () {
              setState(() {
                completedChecklist.clear();
              });
            },
            icon: const Icon(Icons.refresh, size: 17),
            label: const Text('Reset checklist'),
          ),
        ],
      ),
    );
  }

  Widget buildBudgetSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionHeading(
            'Rencana Anggaran Pendakian',
            'Hitung perkiraan biaya sebelum berangkat.',
          ),
          const SizedBox(height: 20),

          const Text(
            '1. Pilih Destinasi Gunung',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 9),
          DropdownButtonFormField<Mountain>(
            initialValue: selectedMountain,
            isExpanded: true,
            decoration: inputDecoration('Pilih gunung'),
            items: mountainList.map((mountain) {
              return DropdownMenuItem(
                value: mountain,
                child: Text(mountain.name),
              );
            }).toList(),
            onChanged: (mountain) {
              if (mountain != null) {
                selectMountainForBudget(mountain);
              }
            },
          ),

          const SizedBox(height: 18),
          const Text(
            '2. Kota Asal Keberangkatan',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 9),
          DropdownButtonFormField<String>(
            initialValue: originCity,
            isExpanded: true,
            decoration: inputDecoration(
              'Pilih kota asal',
              icon: Icons.location_city,
            ),
            items: originCoordinates.keys.map((city) {
              return DropdownMenuItem<String>(
                value: city,
                child: Text(city),
              );
            }).toList(),
            onChanged: (city) {
              if (city != null) {
                setState(() {
                  originCity = city;
                });
              }
            },
          ),
          const SizedBox(height: 6),
          Text(
            'Perkiraan jarak ke basecamp: ${oneWayDistanceKm.round()} km (sekali jalan).',
            style: const TextStyle(fontSize: 11, color: muted),
          ),

          const SizedBox(height: 20),
          const Text(
            '3. Tanggal Pendakian',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 9),
          InkWell(
            onTap: chooseDate,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cream,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: forest),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${selectedDate.day.toString().padLeft(2, '0')}/'
                      '${selectedDate.month.toString().padLeft(2, '0')}/'
                      '${selectedDate.year}',
                    ),
                  ),
                  const Icon(Icons.keyboard_arrow_down),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          const Text(
            '4. Tarif Berdasarkan Tanggal',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Tanggal terpilih otomatis termasuk kategori $dayType.',
            style: const TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.confirmation_number, color: forest),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Estimasi tiket masuk / pendakian',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                Text(
                  rupiah(ticketFee),
                  style: const TextStyle(
                    color: forest,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          const Text(
            '5. Pilih Gaya Pendakian',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 9),
          DropdownButtonFormField<String>(
            initialValue: hikingStyle,
            isExpanded: true,
            decoration: inputDecoration('Pilih gaya pendakian'),
            items: styles.map((style) {
              return DropdownMenuItem(
                value: style,
                child: Text(style),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  hikingStyle = value;
                  completedChecklist.clear();
                });
              }
            },
          ),

          const SizedBox(height: 20),
          const Text(
            '6. Pilih Transportasi',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            'Biaya otomatis menyesuaikan kota asal dan gunung tujuan.',
            style: TextStyle(fontSize: 11, color: muted),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: transportChoice(
                  'Umum',
                  'Estimasi per orang',
                  Icons.directions_bus,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: transportChoice(
                  'Pribadi',
                  'BBM + tol, per kendaraan',
                  Icons.directions_car,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),
          const Text(
            '7. Perkiraan Pengeluaran Lain',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          amountInput(
            label: 'Anggaran makan dan minum',
            value: mealBudget,
            onChanged: (value) {
              setState(() {
                mealBudget = value;
              });
            },
          ),
          const SizedBox(height: 10),
          amountInput(
            label: 'Biaya tambahan / lokal',
            value: extraBudget,
            onChanged: (value) {
              setState(() {
                extraBudget = value;
              });
            },
          ),

          const SizedBox(height: 22),
          const Divider(),
          const SizedBox(height: 12),
          const Text(
            'Rincian Estimasi Anggaran',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: darkGreen,
            ),
          ),
          const SizedBox(height: 14),
          budgetRow('Tiket masuk / pendakian', ticketFee),
          budgetRow(
            transportType == 'Umum'
                ? 'Transportasi umum (per orang, PP)'
                : 'Kendaraan pribadi (per kendaraan, PP)',
            transportCost,
          ),
          budgetRow('Camping', campingCost),
          budgetRow('Makan dan minum', mealBudget),
          budgetRow('Biaya tambahan / lokal', extraBudget),
          const Divider(height: 25),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: darkGreen,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'TOTAL ESTIMASI',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  rupiah(totalBudget),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          const Text(
            'Biaya merupakan gambaran estimasi. Transportasi dihitung dari kota asal dan jarak perkiraan ke basecamp. Transportasi umum dihitung per orang, sedangkan kendaraan pribadi dihitung per kendaraan termasuk perkiraan BBM dan tol pulang-pergi. Jarak dan tarif bukan data rute langsung; biaya sebenarnya dapat berubah sesuai rute, harga BBM, tarif tol, operator, dan kondisi perjalanan.',
            style: TextStyle(
              color: muted,
              fontSize: 11,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Rencana Pendakian'),
                      content: Text(
                        'Tujuan: ${selectedMountain.name}\n'
                        'Kota asal: $originCity\n'
                        'Tanggal: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}\n'
                        'Kategori tanggal: $dayType (otomatis)\n'
                        'Gaya: $hikingStyle\n'
                        'Transportasi: $transportType\n'
                        'Jarak: ${oneWayDistanceKm.round()} km sekali jalan\n'
                        'Estimasi transportasi: ${rupiah(transportCost)} '
                        '(${transportType == 'Umum' ? 'per orang' : 'per kendaraan'}, PP)\n\n'
                        'Total estimasi: ${rupiah(totalBudget)}',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Tutup'),
                        ),
                      ],
                    );
                  },
                );
              },
              icon: const Icon(Icons.receipt_long),
              label: const Text('Lihat Ringkasan Perjalanan'),
              style: OutlinedButton.styleFrom(
                foregroundColor: forest,
                side: const BorderSide(color: forest),
                padding: const EdgeInsets.all(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget transportChoice(
    String value,
    String subtitle,
    IconData icon,
  ) {
    final selected = transportType == value;

    return InkWell(
      onTap: () {
        setState(() {
          transportType = value;
        });
      },
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE5F0E8) : cream,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? forest : Colors.black12,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: forest, size: 25),
            const SizedBox(height: 7),
            Text(
              value == 'Umum' ? 'Transportasi Umum' : 'Kendaraan Pribadi',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: muted,
                fontSize: 10,
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle,
                color: forest,
                size: 17,
              ),
          ],
        ),
      ),
    );
  }

  Widget amountInput({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          IconButton(
            onPressed: () => onChanged((value - 10000).clamp(0, 100000000).toInt()),
            icon: const Icon(Icons.remove_circle_outline, size: 20),
          ),
          Text(
            rupiah(value),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            onPressed: () => onChanged(value + 10000),
            icon: const Icon(Icons.add_circle_outline, size: 20),
          ),
        ],
      ),
    );
  }

  Widget budgetRow(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: muted,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            rupiah(value),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: darkGreen,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: darkGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.landscape,
            size: 32,
            color: Colors.white,
          ),
          SizedBox(height: 8),
          Text(
            'HIKEVENTURE',
            style: TextStyle(
              fontSize: 19,
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Explore the mountains, enjoy the journey.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 12),
          Text(
            '© 2026 HIKEVENTURE',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

Widget mountainImage(String path, {double? height}) {
  return Image.asset(
    path,
    height: height,
    width: double.infinity,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return Container(
        height: height,
        width: double.infinity,
        color: const Color(0xFFDCE8DF),
        child: const Icon(
          Icons.landscape,
          size: 55,
          color: forest,
        ),
      );
    },
  );
}

Widget sectionHeading(String title, String subtitle) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: darkGreen,
          fontSize: 22,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        subtitle,
        style: const TextStyle(
          color: muted,
          fontSize: 12,
        ),
      ),
    ],
  );
}

Widget infoPill(String text, IconData icon) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 10,
      vertical: 7,
    ),
    decoration: BoxDecoration(
      color: const Color(0xFFE5F0E8),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: forest),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: forest,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

InputDecoration inputDecoration(
  String hint, {
  IconData? icon,
}) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: icon == null ? null : Icon(icon, color: forest),
    filled: true,
    fillColor: cream,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 14,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  );
}
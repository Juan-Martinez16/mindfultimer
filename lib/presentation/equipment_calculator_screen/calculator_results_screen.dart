import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/models/process_input.dart';
import '../../core/models/equipment.dart';
import '../../core/models/calculation_ratios.dart';
import '../../core/services/equipment_sizing_service.dart';
import 'equipment_detail_screen.dart';

/// Calculator Results Screen
/// Displays calculated equipment with visualizations
class CalculatorResultsScreen extends StatefulWidget {
  final ProcessInput input;
  final CalculationRatios ratios;

  const CalculatorResultsScreen({
    Key? key,
    required this.input,
    required this.ratios,
  }) : super(key: key);

  @override
  State<CalculatorResultsScreen> createState() =>
      _CalculatorResultsScreenState();
}

class _CalculatorResultsScreenState extends State<CalculatorResultsScreen>
    with SingleTickerProviderStateMixin {
  late List<Equipment> _equipment;
  late Map<String, double> _tonnageSummary;
  late TabController _tabController;
  int _selectedView = 0; // 0: List, 1: Chart, 2: Flow

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _calculateEquipment();
  }

  void _calculateEquipment() {
    final service = EquipmentSizingService(ratios: widget.ratios);
    _equipment = service.calculateAllEquipment(widget.input);
    _tonnageSummary = service.getTonnageSummary(_equipment);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment Sizing Results'),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareResults,
            tooltip: 'Share Results',
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Header
          _buildSummaryHeader(),

          // View Selector
          _buildViewSelector(),

          // Content
          Expanded(
            child: IndexedStack(
              index: _selectedView,
              children: [
                _buildListView(),
                _buildChartView(),
                _buildFlowDiagram(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader() {
    final totalTonnage = _tonnageSummary['Total'] ?? 0;
    final equipmentCount = _equipment.length;

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade700, Colors.green.shade900],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSummaryItem(
                'Total Equipment',
                equipmentCount.toString(),
                Icons.inventory_2,
              ),
              Container(
                height: 40,
                width: 1,
                color: Colors.white30,
              ),
              _buildSummaryItem(
                'Total Tonnage',
                '${totalTonnage.toStringAsFixed(1)} tons',
                Icons.scale,
              ),
            ],
          ),
          SizedBox(height: 1.h),
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildProductionInfo(
                  'Oil',
                  '${widget.input.oilBarrelsPerDay.toStringAsFixed(0)} BPD',
                ),
                _buildProductionInfo(
                  'Water',
                  '${widget.input.waterBarrelsPerDay.toStringAsFixed(0)} BPD',
                ),
                _buildProductionInfo(
                  'Gas',
                  '${widget.input.gasProductionMMSCFD.toStringAsFixed(2)} MMSCFD',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 32),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }

  Widget _buildProductionInfo(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 9.sp,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildViewSelector() {
    return Container(
      margin: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildViewButton(0, Icons.list, 'List'),
          _buildViewButton(1, Icons.pie_chart, 'Charts'),
          _buildViewButton(2, Icons.account_tree, 'Flow'),
        ],
      ),
    );
  }

  Widget _buildViewButton(int index, IconData icon, String label) {
    final isSelected = _selectedView == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedView = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.shade700 : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? Colors.white : Colors.grey.shade600,
                size: 24,
              ),
              SizedBox(height: 0.5.h),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                  fontSize: 10.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildListView() {
    // Group equipment by category
    final Map<EquipmentCategory, List<Equipment>> groupedEquipment = {};
    for (var equip in _equipment) {
      groupedEquipment.putIfAbsent(equip.category, () => []).add(equip);
    }

    return ListView(
      padding: EdgeInsets.all(2.w),
      children: [
        // Category-wise listing
        ...groupedEquipment.entries.map((entry) {
          final category = entry.key;
          final items = entry.value;
          final categoryTonnage =
              items.fold<double>(0, (sum, e) => sum + e.totalWeightTons);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCategoryHeader(
                items.first.categoryName,
                items.length,
                categoryTonnage,
              ),
              ...items.map((equip) => _buildEquipmentCard(equip)),
              SizedBox(height: 2.h),
            ],
          );
        }).toList(),

        // Tonnage Summary
        _buildTonnageSummaryCard(),
      ],
    );
  }

  Widget _buildCategoryHeader(String name, int count, double tonnage) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.h, top: 1.h),
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            name,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade900,
            ),
          ),
          Text(
            '$count items • ${tonnage.toStringAsFixed(1)} tons',
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquipmentCard(Equipment equipment) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 1.h),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showEquipmentDetail(equipment),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(3.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      color: _getCategoryColor(equipment.category),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getCategoryIcon(equipment.category),
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          equipment.name,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          equipment.id,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ],
              ),
              SizedBox(height: 1.h),
              Divider(),
              SizedBox(height: 0.5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildSpecItem(
                    'Size',
                    '${equipment.diameterFt.toStringAsFixed(1)}\' × ${equipment.lengthFt.toStringAsFixed(1)}\'',
                  ),
                  _buildSpecItem(
                    'Qty',
                    '${equipment.quantity}',
                  ),
                  _buildSpecItem(
                    'Weight',
                    '${equipment.totalWeightTons.toStringAsFixed(1)} tons',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9.sp,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTonnageSummaryCard() {
    return Card(
      elevation: 4,
      color: Colors.blue.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tonnage Breakdown',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
            ),
            SizedBox(height: 1.h),
            Divider(),
            ..._tonnageSummary.entries.map((entry) {
              if (entry.key == 'Total') return SizedBox.shrink();
              return _buildTonnageRow(entry.key, entry.value);
            }).toList(),
            Divider(thickness: 2),
            _buildTonnageRow(
              'TOTAL',
              _tonnageSummary['Total']!,
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTonnageRow(String label, double tonnage, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 12.sp : 11.sp,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '${tonnage.toStringAsFixed(1)} tons',
            style: TextStyle(
              fontSize: isTotal ? 12.sp : 11.sp,
              fontWeight: FontWeight.bold,
              color: isTotal ? Colors.blue.shade900 : Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartView() {
    return ListView(
      padding: EdgeInsets.all(3.w),
      children: [
        // Pie Chart - Tonnage by Category
        _buildPieChart(),
        SizedBox(height: 2.h),

        // Bar Chart - Equipment Count by Category
        _buildBarChart(),
        SizedBox(height: 2.h),

        // Process Flow Summary
        _buildProcessFlowSummary(),
      ],
    );
  }

  Widget _buildPieChart() {
    final sections = <PieChartSectionData>[];
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.amber,
    ];

    int colorIndex = 0;
    _tonnageSummary.forEach((key, value) {
      if (key != 'Total') {
        sections.add(
          PieChartSectionData(
            value: value,
            title: '${value.toStringAsFixed(0)}t',
            color: colors[colorIndex % colors.length],
            radius: 100,
            titleStyle: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
        colorIndex++;
      }
    });

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Column(
          children: [
            Text(
              'Tonnage Distribution by Category',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2.h),
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
            SizedBox(height: 2.h),
            Wrap(
              spacing: 2.w,
              runSpacing: 1.h,
              children: List.generate(
                sections.length,
                (index) => _buildLegendItem(
                  _tonnageSummary.keys.elementAt(index),
                  colors[index % colors.length],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 1.w),
        Text(
          label,
          style: TextStyle(fontSize: 9.sp),
        ),
      ],
    );
  }

  Widget _buildBarChart() {
    final Map<String, int> categoryCount = {};
    for (var equip in _equipment) {
      categoryCount[equip.categoryName] =
          (categoryCount[equip.categoryName] ?? 0) + equip.quantity;
    }

    final barGroups = <BarChartGroupData>[];
    int index = 0;
    categoryCount.forEach((category, count) {
      barGroups.add(
        BarChartGroupData(
          x: index,
          barRods: [
            BarChartRodData(
              toY: count.toDouble(),
              color: Colors.blue.shade700,
              width: 20,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
      index++;
    });

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Column(
          children: [
            Text(
              'Equipment Count by Category',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2.h),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: barGroups,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final categories = categoryCount.keys.toList();
                          if (value.toInt() < categories.length) {
                            return Padding(
                              padding: EdgeInsets.only(top: 1.h),
                              child: Text(
                                categories[value.toInt()].split(' ')[0],
                                style: TextStyle(fontSize: 8.sp),
                              ),
                            );
                          }
                          return Text('');
                        },
                      ),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessFlowSummary() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Process Flow Summary',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 1.h),
            Divider(),
            _buildFlowStep('1', 'Inlet Separation', 'Primary 3-phase separator'),
            _buildFlowStep('2', 'Oil Treatment', 'Heating, dehydration, dewaxing'),
            _buildFlowStep('3', 'Water Treatment', 'Flotation, filtration'),
            _buildFlowStep('4', 'Gas Treatment', 'Scrubbing, dehydration'),
            _buildFlowStep('5', 'Export', 'Metering and storage'),
          ],
        ),
      ),
    );
  }

  Widget _buildFlowStep(String step, String title, String desc) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.blue.shade700,
            child: Text(
              step,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowDiagram() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(3.w),
      child: Column(
        children: [
          Text(
            'Process Flow Diagram',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2.h),
          _buildSimpleFlowDiagram(),
        ],
      ),
    );
  }

  Widget _buildSimpleFlowDiagram() {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          _buildFlowBox('WELLHEAD', Colors.green),
          _buildFlowArrow(),
          _buildFlowBox('3-PHASE SEPARATOR', Colors.blue),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildFlowArrow(),
                    _buildFlowBox('OIL\nTREATMENT', Colors.orange, small: true),
                    _buildFlowArrow(),
                    _buildFlowBox('STORAGE', Colors.brown, small: true),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _buildFlowArrow(),
                    _buildFlowBox('WATER\nTREATMENT', Colors.cyan, small: true),
                    _buildFlowArrow(),
                    _buildFlowBox('DISPOSAL', Colors.grey, small: true),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _buildFlowArrow(),
                    _buildFlowBox('GAS\nTREATMENT', Colors.red, small: true),
                    _buildFlowArrow(),
                    _buildFlowBox('EXPORT', Colors.purple, small: true),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFlowBox(String label, Color color, {bool small = false}) {
    return Container(
      padding: EdgeInsets.all(small ? 2.w : 3.w),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: small ? 9.sp : 11.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildFlowArrow() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Icon(
        Icons.arrow_downward,
        color: Colors.grey.shade600,
        size: 24,
      ),
    );
  }

  Color _getCategoryColor(EquipmentCategory category) {
    switch (category) {
      case EquipmentCategory.separation:
        return Colors.blue.shade700;
      case EquipmentCategory.heating:
        return Colors.orange.shade700;
      case EquipmentCategory.waterTreatment:
        return Colors.cyan.shade700;
      case EquipmentCategory.oilTreatment:
        return Colors.amber.shade700;
      case EquipmentCategory.gasTreatment:
        return Colors.red.shade700;
      case EquipmentCategory.solidsRemoval:
        return Colors.brown.shade700;
      case EquipmentCategory.auxiliaries:
        return Colors.purple.shade700;
    }
  }

  IconData _getCategoryIcon(EquipmentCategory category) {
    switch (category) {
      case EquipmentCategory.separation:
        return Icons.filter_alt;
      case EquipmentCategory.heating:
        return Icons.whatshot;
      case EquipmentCategory.waterTreatment:
        return Icons.water_drop;
      case EquipmentCategory.oilTreatment:
        return Icons.oil_barrel;
      case EquipmentCategory.gasTreatment:
        return Icons.air;
      case EquipmentCategory.solidsRemoval:
        return Icons.cleaning_services;
      case EquipmentCategory.auxiliaries:
        return Icons.settings;
    }
  }

  void _showEquipmentDetail(Equipment equipment) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EquipmentDetailScreen(equipment: equipment),
      ),
    );
  }

  void _shareResults() {
    // TODO: Implement PDF export or share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Export functionality coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../core/models/equipment.dart';

/// Equipment Detail Screen
/// Shows detailed specifications and calculations for a single equipment
class EquipmentDetailScreen extends StatelessWidget {
  final Equipment equipment;

  const EquipmentDetailScreen({
    Key? key,
    required this.equipment,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(equipment.name),
        elevation: 2,
      ),
      body: ListView(
        padding: EdgeInsets.all(3.w),
        children: [
          // Equipment Header Card
          _buildHeaderCard(),
          SizedBox(height: 2.h),

          // Physical Specifications
          _buildSectionCard(
            'Physical Specifications',
            Icons.straighten,
            _buildPhysicalSpecs(),
          ),
          SizedBox(height: 2.h),

          // Process Specifications
          _buildSectionCard(
            'Process Specifications',
            Icons.settings,
            _buildProcessSpecs(),
          ),
          SizedBox(height: 2.h),

          // Sizing Method
          _buildSectionCard(
            'Sizing Method & Standards',
            Icons.calculate,
            _buildSizingMethod(),
          ),
          SizedBox(height: 2.h),

          // Calculations
          if (equipment.calculations.isNotEmpty)
            _buildSectionCard(
              'Detailed Calculations',
              Icons.functions,
              _buildCalculations(),
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_getCategoryColor(), _getCategoryColor().withOpacity(0.7)],
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              _getCategoryIcon(),
              size: 48,
              color: Colors.white,
            ),
            SizedBox(height: 1.h),
            Text(
              equipment.name,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 0.5.h),
            Text(
              equipment.id,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(height: 1.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                equipment.categoryName,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, Widget content) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: _getCategoryColor(), size: 24),
                SizedBox(width: 2.w),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Divider(),
            SizedBox(height: 1.h),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildPhysicalSpecs() {
    return Column(
      children: [
        _buildSpecRow('Length', '${equipment.lengthFt.toStringAsFixed(1)} ft'),
        _buildSpecRow('Diameter', '${equipment.diameterFt.toStringAsFixed(1)} ft'),
        _buildSpecRow('Volume', '${equipment.volumeBarrels.toStringAsFixed(1)} bbl'),
        _buildSpecRow('Quantity', '${equipment.quantity}'),
        _buildSpecRow(
          'Unit Weight',
          '${equipment.weightTons.toStringAsFixed(1)} tons',
        ),
        _buildSpecRow(
          'Total Weight',
          '${equipment.totalWeightTons.toStringAsFixed(1)} tons',
          highlight: true,
        ),
      ],
    );
  }

  Widget _buildProcessSpecs() {
    return Column(
      children: equipment.specifications.entries.map((entry) {
        return _buildSpecRow(
          _formatKey(entry.key),
          _formatValue(entry.value),
        );
      }).toList(),
    );
  }

  Widget _buildSizingMethod() {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        equipment.sizingMethod,
        style: TextStyle(
          fontSize: 11.sp,
          color: Colors.grey.shade800,
          height: 1.5,
        ),
      ),
    );
  }

  Widget _buildCalculations() {
    return Column(
      children: equipment.calculations.entries.map((entry) {
        return _buildSpecRow(
          _formatKey(entry.key),
          entry.value.toStringAsFixed(2),
        );
      }).toList(),
    );
  }

  Widget _buildSpecRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: Colors.grey.shade700,
                fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: highlight ? _getCategoryColor() : Colors.grey.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatKey(String key) {
    // Convert camelCase to Title Case with spaces
    return key
        .replaceAllMapped(
          RegExp(r'([A-Z])'),
          (match) => ' ${match.group(1)}',
        )
        .trim()
        .split(' ')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String _formatValue(dynamic value) {
    if (value is double) {
      return value.toStringAsFixed(2);
    } else if (value is int) {
      return value.toString();
    } else if (value is bool) {
      return value ? 'Yes' : 'No';
    } else {
      return value.toString();
    }
  }

  Color _getCategoryColor() {
    switch (equipment.category) {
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

  IconData _getCategoryIcon() {
    switch (equipment.category) {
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
}

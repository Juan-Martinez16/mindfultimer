import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import '../../core/models/process_input.dart';
import '../../core/models/calculation_ratios.dart';
import 'calculator_results_screen.dart';

/// Equipment Calculator Screen
/// Interactive form for oil & gas process equipment sizing
class EquipmentCalculatorScreen extends StatefulWidget {
  const EquipmentCalculatorScreen({Key? key}) : super(key: key);

  @override
  State<EquipmentCalculatorScreen> createState() =>
      _EquipmentCalculatorScreenState();
}

class _EquipmentCalculatorScreenState
    extends State<EquipmentCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();

  // Input controllers
  final _liquidBPDController = TextEditingController(text: '5000');
  final _bswController = TextEditingController(text: '10');
  final _gasMMSCFDController = TextEditingController(text: '2.5');
  final _apiGravityController = TextEditingController(text: '35');
  final _pressureController = TextEditingController(text: '100');
  final _tempController = TextEditingController(text: '80');

  // Contaminant flags
  bool _highH2S = false;
  bool _hasSand = false;
  bool _hasWax = false;
  bool _hasParaffin = false;

  // Advanced settings
  bool _showAdvanced = false;
  final CalculationRatios _ratios = CalculationRatios();

  @override
  void dispose() {
    _liquidBPDController.dispose();
    _bswController.dispose();
    _gasMMSCFDController.dispose();
    _apiGravityController.dispose();
    _pressureController.dispose();
    _tempController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (_formKey.currentState!.validate()) {
      final input = ProcessInput(
        liquidBarrelsPerDay: double.parse(_liquidBPDController.text),
        bswPercent: double.parse(_bswController.text),
        gasProductionMMSCFD: double.parse(_gasMMSCFDController.text),
        apiGravity: double.parse(_apiGravityController.text),
        highH2S: _highH2S,
        hasSand: _hasSand,
        hasWax: _hasWax,
        hasParaffin: _hasParaffin,
        operatingPressurePsi: double.parse(_pressureController.text),
        operatingTempF: double.parse(_tempController.text),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CalculatorResultsScreen(
            input: input,
            ratios: _ratios,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oil & Gas Equipment Sizing'),
        elevation: 2,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(4.w),
          children: [
            // Header
            _buildHeader(),
            SizedBox(height: 3.h),

            // Primary Inputs Section
            _buildSectionTitle('Primary Production Data'),
            _buildCard([
              _buildNumberField(
                controller: _liquidBPDController,
                label: 'Total Liquid Production',
                unit: 'BPD (Barrels per Day)',
                hint: 'e.g., 5000',
              ),
              _buildNumberField(
                controller: _bswController,
                label: 'BSW (Basic Sediment & Water)',
                unit: '%',
                hint: 'e.g., 10',
                max: 100,
              ),
              _buildNumberField(
                controller: _gasMMSCFDController,
                label: 'Gas Production',
                unit: 'MMSCFD (Million Std Cu Ft/Day)',
                hint: 'e.g., 2.5',
              ),
              _buildNumberField(
                controller: _apiGravityController,
                label: 'API Gravity',
                unit: '°API',
                hint: 'e.g., 35',
              ),
            ]),

            SizedBox(height: 2.h),

            // Operating Conditions
            _buildSectionTitle('Operating Conditions'),
            _buildCard([
              _buildNumberField(
                controller: _pressureController,
                label: 'Operating Pressure',
                unit: 'PSI',
                hint: 'e.g., 100',
              ),
              _buildNumberField(
                controller: _tempController,
                label: 'Operating Temperature',
                unit: '°F',
                hint: 'e.g., 80',
              ),
            ]),

            SizedBox(height: 2.h),

            // Contaminants & Special Conditions
            _buildSectionTitle('Contaminants & Special Conditions'),
            _buildCard([
              _buildCheckbox(
                'High H2S Content',
                _highH2S,
                (val) => setState(() => _highH2S = val!),
                'Requires amine treating and sulfur recovery',
              ),
              _buildCheckbox(
                'Sand Production',
                _hasSand,
                (val) => setState(() => _hasSand = val!),
                'Requires desanding equipment',
              ),
              _buildCheckbox(
                'Wax Content',
                _hasWax,
                (val) => setState(() => _hasWax = val!),
                'Requires heating and dewaxing',
              ),
              _buildCheckbox(
                'Paraffin Issues',
                _hasParaffin,
                (val) => setState(() => _hasParaffin = val!),
                'Requires hot oil system',
              ),
            ]),

            SizedBox(height: 2.h),

            // Advanced Settings (Calculation Ratios)
            _buildAdvancedSettings(),

            SizedBox(height: 3.h),

            // Calculate Button
            _buildCalculateButton(),

            SizedBox(height: 2.h),

            // Info Footer
            _buildInfoFooter(),

            SizedBox(height: 3.h),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade700, Colors.blue.shade900],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.engineering, size: 48, color: Colors.white),
          SizedBox(height: 1.h),
          Text(
            'Process Equipment Sizing Calculator',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 0.5.h),
          Text(
            'Industry-standard calculations based on API, GPSA, and vendor standards',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 10.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
          color: Colors.blue.shade900,
        ),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(3.w),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required String unit,
    required String hint,
    double? max,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        decoration: InputDecoration(
          labelText: label,
          suffixText: unit,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Required';
          }
          final num = double.tryParse(value);
          if (num == null || num < 0) {
            return 'Invalid number';
          }
          if (max != null && num > max) {
            return 'Maximum $max';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildCheckbox(
    String title,
    bool value,
    Function(bool?) onChanged,
    String subtitle,
  ) {
    return CheckboxListTile(
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 10.sp)),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: Colors.blue.shade700,
    );
  }

  Widget _buildAdvancedSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _showAdvanced = !_showAdvanced),
          child: Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _showAdvanced
                      ? Icons.arrow_drop_down
                      : Icons.arrow_right,
                  color: Colors.blue.shade700,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Advanced Settings (Calculation Ratios)',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_showAdvanced) ...[
          SizedBox(height: 2.h),
          _buildCard([
            Text(
              'Default industry-standard ratios are applied. These can be customized in the results screen.',
              style: TextStyle(
                fontSize: 10.sp,
                color: Colors.grey.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
            SizedBox(height: 1.h),
            _buildRatioInfo('Oil Retention Time', '${_ratios.oilRetentionTime} min'),
            _buildRatioInfo('Water Retention Time', '${_ratios.waterRetentionTime} min'),
            _buildRatioInfo('Separator L/D Ratio', '${_ratios.separatorLDRatio}:1'),
            _buildRatioInfo('Design Margin', '${(_ratios.safetyFactor - 1) * 100}%'),
          ]),
        ],
      ],
    );
  }

  Widget _buildRatioInfo(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 11.sp)),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculateButton() {
    return ElevatedButton(
      onPressed: _calculate,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(vertical: 2.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 3,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calculate, size: 24),
          SizedBox(width: 2.w),
          Text(
            'CALCULATE EQUIPMENT',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoFooter() {
    return Container(
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.amber.shade900, size: 20),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              'Calculations follow API 12J, GPSA Engineering Data Book, and industry best practices',
              style: TextStyle(
                fontSize: 9.sp,
                color: Colors.amber.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

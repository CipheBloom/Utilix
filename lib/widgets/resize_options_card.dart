import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ResizeOptionsCard extends StatelessWidget {
  final String resizeMode;
  final bool maintainAspectRatio;
  final TextEditingController widthController;
  final TextEditingController heightController;
  final TextEditingController sizeController;
  final int? originalWidth;
  final int? originalHeight;
  final Function(String) onResizeModeChanged;
  final Function(bool) onAspectRatioChanged;
  final Function(String) onWidthChanged;
  final Function(String) onHeightChanged;

  const ResizeOptionsCard({
    super.key,
    required this.resizeMode,
    required this.maintainAspectRatio,
    required this.widthController,
    required this.heightController,
    required this.sizeController,
    required this.originalWidth,
    required this.originalHeight,
    required this.onResizeModeChanged,
    required this.onAspectRatioChanged,
    required this.onWidthChanged,
    required this.onHeightChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resize Options',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Resize Mode Selection
            _buildResizeModeSelection(context),
            
            const SizedBox(height: 16),
            
            // Resize Controls
            _buildResizeControls(context),
          ],
        ),
      ),
    );
  }

  Widget _buildResizeModeSelection(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resize Method',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Dimensions'),
              selected: resizeMode == 'dimensions',
              onSelected: (selected) {
                if (selected) onResizeModeChanged('dimensions');
              },
            ),
            ChoiceChip(
              label: const Text('Width'),
              selected: resizeMode == 'width',
              onSelected: (selected) {
                if (selected) onResizeModeChanged('width');
              },
            ),
            ChoiceChip(
              label: const Text('Height'),
              selected: resizeMode == 'height',
              onSelected: (selected) {
                if (selected) onResizeModeChanged('height');
              },
            ),
            ChoiceChip(
              label: const Text('File Size'),
              selected: resizeMode == 'size',
              onSelected: (selected) {
                if (selected) onResizeModeChanged('size');
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildResizeControls(BuildContext context) {
    switch (resizeMode) {
      case 'dimensions':
        return _buildDimensionsControls(context);
      case 'width':
        return _buildWidthControls(context);
      case 'height':
        return _buildHeightControls(context);
      case 'size':
        return _buildSizeControls(context);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildDimensionsControls(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: widthController,
                decoration: const InputDecoration(
                  labelText: 'Width (px)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.width_normal_outlined),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: onWidthChanged,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: heightController,
                decoration: const InputDecoration(
                  labelText: 'Height (px)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.height_outlined),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: onHeightChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CheckboxListTile(
          title: const Text('Maintain aspect ratio'),
          subtitle: const Text('Keep original proportions'),
          value: maintainAspectRatio,
          onChanged: (value) => onAspectRatioChanged(value ?? true),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        if (originalWidth != null && originalHeight != null)
          _buildOriginalDimensionsInfo(context),
      ],
    );
  }

  Widget _buildWidthControls(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: widthController,
          decoration: const InputDecoration(
            labelText: 'Target Width (px)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.width_normal_outlined),
            helperText: 'Height will be calculated automatically',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onWidthChanged,
        ),
        if (originalWidth != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Original width: ${originalWidth}px',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeightControls(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: heightController,
          decoration: const InputDecoration(
            labelText: 'Target Height (px)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.height_outlined),
            helperText: 'Width will be calculated automatically',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onHeightChanged,
        ),
        if (originalHeight != null)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              'Original height: ${originalHeight}px',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSizeControls(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: sizeController,
          decoration: const InputDecoration(
            labelText: 'Target File Size (MB)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.storage_outlined),
            helperText: 'Approximate target file size',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                Icons.info_outline,
                size: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'The app will resize and compress the image to approximate the target file size.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOriginalDimensionsInfo(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Text(
            'Original: ${originalWidth} × ${originalHeight}px',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

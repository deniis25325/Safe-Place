import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:safe_place/core/theme/app_colors.dart';
import 'package:safe_place/features/home/domain/models/crime_zone.dart';
import 'package:safe_place/features/reports/domain/models/safety_report.dart';
import 'package:safe_place/features/reports/presentation/controllers/report_controller.dart';
import 'package:safe_place/shared/widgets/safe_place_primary_button.dart';
import 'package:safe_place/shared/widgets/safe_place_surface_card.dart';
import 'package:safe_place/shared/widgets/safe_place_text_field.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({
    super.key,
    required this.reportController,
    required this.reporterName,
    required this.selectedZone,
  });

  final ReportController reportController;
  final String reporterName;
  final CrimeZone? selectedZone;

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _zoneController = TextEditingController();
  final _picker = ImagePicker();

  SafetyReportType _selectedType = SafetyReportType.suspiciousActivity;
  XFile? _pickedVideo;

  @override
  void initState() {
    super.initState();
    _zoneController.text = SafetyReport.resolveZoneTitle(widget.selectedZone);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _zoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.homeBackgroundTop,
              AppColors.homeBackgroundBottom,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Volver',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Nueva denuncia',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SafePlaceSurfaceCard(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DropdownButtonFormField<SafetyReportType>(
                          initialValue: _selectedType,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de denuncia',
                          ),
                          items: SafetyReportType.values
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type.label),
                                ),
                              )
                              .toList(),
                          onChanged: (type) {
                            if (type == null) {
                              return;
                            }
                            setState(() => _selectedType = type);
                          },
                        ),
                        const SizedBox(height: 14),
                        SafePlaceTextField(
                          controller: _zoneController,
                          label: 'Zona detectada',
                          hint: 'Zona no especificada',
                        ),
                        const SizedBox(height: 14),
                        SafePlaceTextField(
                          controller: _descriptionController,
                          label: 'Descripcion',
                          hint: 'Explica brevemente que esta ocurriendo',
                          textInputAction: TextInputAction.done,
                          validator: (value) {
                            final description = value?.trim() ?? '';
                            if (description.length < 12) {
                              return 'Describe la situacion con al menos 12 caracteres.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _VideoEvidenceSection(
                          pickedVideo: _pickedVideo,
                          onRecordVideo: () =>
                              _pickVideo(source: ImageSource.camera),
                          onUploadVideo: () =>
                              _pickVideo(source: ImageSource.gallery),
                        ),
                        const SizedBox(height: 20),
                        SafePlacePrimaryButton(
                          label: 'Guardar denuncia',
                          onPressed: _submitReport,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickVideo({required ImageSource source}) async {
    final pickedVideo = await _picker.pickVideo(
      source: source,
      maxDuration: const Duration(minutes: 2),
    );

    if (pickedVideo == null || !mounted) {
      return;
    }

    setState(() => _pickedVideo = pickedVideo);
  }

  void _submitReport() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    widget.reportController.addReport(
      reporterName: widget.reporterName,
      zoneTitle: _zoneController.text.trim().isEmpty
          ? SafetyReport.resolveZoneTitle(widget.selectedZone)
          : _zoneController.text.trim(),
      type: _selectedType,
      description: _descriptionController.text,
      videoPath: _pickedVideo?.path,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Denuncia guardada en tu historial local.'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop();
  }
}

class _VideoEvidenceSection extends StatelessWidget {
  const _VideoEvidenceSection({
    required this.pickedVideo,
    required this.onRecordVideo,
    required this.onUploadVideo,
  });

  final XFile? pickedVideo;
  final VoidCallback onRecordVideo;
  final VoidCallback onUploadVideo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Video de evidencia',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onRecordVideo,
                icon: const Icon(Icons.videocam_rounded),
                label: const Text('Grabar'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onUploadVideo,
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Subir'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(
                pickedVideo == null
                    ? Icons.movie_creation_outlined
                    : Icons.check_circle_rounded,
                color: AppColors.primaryDark,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  pickedVideo == null ? 'Sin video adjunto' : pickedVideo!.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

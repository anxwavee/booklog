import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/api_error_message.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/date_text.dart';
import '../../../core/widgets/progress_button.dart';
import '../../books/ui/book_cover.dart';
import '../state/diary_controller.dart';
import '../models/diary_entry.dart';
import '../state/diary_validators.dart';
import 'entry_form_args.dart';
import '../models/reading_status.dart';
import 'star_rating_field.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, required this.args});

  final EntryFormArgs args;

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final DiaryEntry _base;
  late final TextEditingController _review;
  late final TextEditingController _dateText;

  late ReadingStatus? _status;
  late double? _rating;
  late DateTime _loggedOn;
  late bool _liked;
  bool _dirty = false;
  bool _saving = false;

  bool get _isNew => widget.args.existing == null;

  @override
  void initState() {
    super.initState();
    _base = widget.args.existing ?? _draftFrom(widget.args);
    _status = _isNew ? null : _base.status;
    _rating = _base.rating;
    _loggedOn = _base.loggedOn;
    _liked = _base.liked;
    _review = TextEditingController(text: _base.review);
    _dateText = TextEditingController(text: shortDate(_loggedOn));
  }

  @override
  void dispose() {
    _review.dispose();
    _dateText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) => _confirmLeave(didPop),
      child: Scaffold(
        appBar: AppBar(title: Text(_isNew ? 'Log a book' : 'Edit entry')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _bookHeader(),
              const SizedBox(height: 16),
              _statusField(),
              _ratingField(),
              _dateField(),
              _reviewField(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I liked it'),
                value: _liked,
                onChanged: (value) => setState(() {
                  _liked = value;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: 16),
              ProgressButton(label: 'Save', isBusy: _saving, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bookHeader() {
    return Row(
      children: [
        BookCover(url: _base.coverUrl, width: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '${_base.title}\n${_base.author}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ],
    );
  }

  Widget _statusField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<ReadingStatus>(
        initialValue: _status,
        validator: DiaryValidators.status,
        decoration: const InputDecoration(
          labelText: 'Status',
          border: OutlineInputBorder(),
        ),
        items: [
          for (final status in ReadingStatus.values)
            DropdownMenuItem(value: status, child: Text(status.label)),
        ],
        onChanged: (value) => setState(() => _status = value),
      ),
    );
  }

  Widget _ratingField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: StarRatingField(
        initialValue: _rating,
        validator: (value) => DiaryValidators.rating(value, _status),
        onChanged: (value) => setState(() => _rating = value),
      ),
    );
  }

  Widget _dateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _dateText,
        readOnly: true,
        onTap: _pickDate,
        validator: (_) => DiaryValidators.loggedOn(_loggedOn, DateTime.now()),
        decoration: const InputDecoration(
          labelText: 'Date',
          suffixIcon: Icon(Icons.calendar_today),
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _reviewField() {
    return TextFormField(
      controller: _review,
      validator: DiaryValidators.review,
      maxLines: 4,
      textInputAction: TextInputAction.done,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
      decoration: const InputDecoration(
        labelText: 'Review (optional)',
        alignLabelWithHint: true,
        border: OutlineInputBorder(),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _loggedOn.isAfter(now) ? now : _loggedOn,
      firstDate: DateTime(1950),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() {
      _loggedOn = picked;
      _dateText.text = shortDate(picked);
      _dirty = true;
    });
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _confirmLeave(bool didPop) async {
    if (didPop) return;
    final leave = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDialog(
        title: 'Discard your changes?',
        message: 'What you entered for this book will be lost.',
        confirmLabel: 'Discard',
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_saving) return;
    final status = _status;
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || status == null) return;
    setState(() => _saving = true);
    final controller = context.read<DiaryController>();
    final entry = DiaryEntry(
      id: _base.id,
      bookKey: _base.bookKey,
      title: _base.title,
      author: _base.author,
      coverId: _base.coverId,
      status: status,
      loggedOn: _loggedOn,
      rating: _rating,
      review: _review.text.trim(),
      liked: _liked,
    );
    try {
      final saved = _isNew
          ? await controller.create(entry)
          : await controller.update(entry);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
    }
  }

  static DiaryEntry _draftFrom(EntryFormArgs args) {
    final book = args.book;
    return DiaryEntry(
      id: '',
      bookKey: book?.key ?? '',
      title: book?.title ?? 'Unknown book',
      author: book?.authorLabel ?? 'Unknown author',
      coverId: book?.coverId,
      status: ReadingStatus.wantToRead,
      loggedOn: DateTime.now(),
    );
  }
}

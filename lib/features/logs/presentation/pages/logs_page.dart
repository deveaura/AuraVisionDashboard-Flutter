import 'dart:async';
import 'dart:js_interop';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'package:web/web.dart' as web;

import '../../../../../../core/constants/app_strings.dart';
import '../../../../../../core/theme/app_styles.dart';
import '../../../../../../shared/presentation/widgets/app_toast.dart';
import '../../../../../../shared/presentation/widgets/loading_dialog.dart';
import '../../../token_management/presentation/cubit/token_management_cubit.dart';
import '../../../violations/data/enums/time_filter_types_enum.dart';
import '../../data/enums/log_event_enum.dart';
import '../cubit/logs_cubit.dart';

class LogsPage extends StatefulWidget {
  const LogsPage({super.key});

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  late final LogsCubit _cubit;
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();
  final _eventController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _cubit = BlocProvider.of<LogsCubit>(context);
    _cubit.init(context);
    _scrollController.addListener(_onScroll);
    _searchController.text = _cubit.state.searchUser;
    _eventController.text = _cubit.state.searchEvent;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _eventController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        _cubit.state.status != LogsStatus.loadingMore &&
        _cubit.state.logsModel?.nextPageUrl != null) {
      _cubit.fetchNextPage(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TokenManagementCubit, TokenManagementState>(
      listener: (context, state) {
        if (state is Authenticated && _cubit.state.status == LogsStatus.error) {
          _cubit.init(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Padding(
            padding: EdgeInsetsDirectional.only(start: 40.w),
            child: Text(AppStrings.activityLogs, style: AppStyles.f20w700).tr(),
          ),
          surfaceTintColor: Theme.of(context).colorScheme.surface,
          actionsPadding: EdgeInsetsDirectional.only(end: 30.w),
          actions: _buildActions(),
        ),
        body: SafeArea(
          child: BlocConsumer<LogsCubit, LogsState>(
            listener: (context, state) {
              if (state.status == LogsStatus.error &&
                  state.message != null &&
                  state.message!.isNotEmpty) {
                AppToast.show(
                  context: context,
                  type: AppToastType.error,
                  description: state.message!,
                );
                _cubit.clearMessage();
              }
            },
            builder: (context, state) {
              if (state.status == LogsStatus.loading) {
                return const LoadingDialog();
              } else if (state.status == LogsStatus.error) {
                return Center(
                  child: Text(state.message ?? AppStrings.errorOccurred).tr(),
                );
              } else if (state.logsModel == null ||
                  state.logsModel!.logModels.isEmpty) {
                return Center(
                  child:
                      Text(
                        AppStrings.noLogsFound,
                        style: AppStyles.f20w400,
                      ).tr(),
                );
              } else {
                return SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Center(
                    child: Column(
                      children: [
                        _buildDataTable(state),
                        if (state.status == LogsStatus.loadingMore)
                          Padding(
                            padding: EdgeInsets.all(12.h),
                            child: const CircularProgressIndicator(),
                          ),
                      ],
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActions() {
    return [
      _buildSearchUserField(),
      10.horizontalSpace,
      _buildSearchEventField(),
      10.horizontalSpace,
      _buildTimeDropdown(),
      10.horizontalSpace,
      // Export to excel button
      IconButton(
        icon: Icon(Icons.file_download),
        tooltip: AppStrings.exportToExcel,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(
            Theme.of(context).colorScheme.primary,
          ),
        ),
        onPressed: _exportToExcel,
      ),
    ];
  }

  Widget _buildSearchUserField() {
    return SizedBox(
      width: 250.w,
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(
            vertical: 15.sp,
            horizontal: 10.sp,
          ),
          hintText: AppStrings.searchUsername.tr(),
          prefixIcon: Icon(Icons.search),
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        ),
        onChanged: _onSearchUserChanged,
      ),
    );
  }

  void _onSearchUserChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 750), () {
      _cubit.updateSearchUser(context, value.trim());
    });
  }

  Widget _buildSearchEventField() {
    return SizedBox(
      width: 200.w,
      child: TypeAheadField<String?>(
        controller: _eventController,
        builder:
            (context, controller, focusNode) => TextField(
              controller: controller,
              focusNode: focusNode,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  vertical: 15.sp,
                  horizontal: 10.sp,
                ),
                hintText: AppStrings.searchEvent.tr(),
                prefixIcon: Icon(Icons.receipt_long_outlined),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              ),
              onSubmitted: (value) {
                _cubit.changeSearchEvent(context, value);
              },
            ),
        suggestionsCallback: (pattern) {
          final eventNames = LogEvent.values.map((e) => e.name).toList();
          return eventNames
              .where(
                (event) =>
                    event.toLowerCase().trim().contains(pattern.toLowerCase()),
              )
              .toList();
        },
        itemBuilder: (context, suggestion) {
          final display =
              suggestion == null ? AppStrings.allEvents.tr() : suggestion.tr();
          return ListTile(
            title: FittedBox(
              alignment: AlignmentDirectional.centerStart,
              fit: BoxFit.scaleDown,
              child: Text(
                display,
                style: AppStyles.f14w400,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        },
        onSelected: (suggestion) {
          _eventController.text = suggestion ?? '';
          _cubit.changeSearchEvent(context, suggestion);
        },
        decorationBuilder:
            (context, child) => Material(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12.r),
              child: child,
            ),
      ),
    );
  }

  Widget _buildTimeDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: BlocBuilder<LogsCubit, LogsState>(
        buildWhen:
            (previous, current) =>
                previous.selectedTime != current.selectedTime,
        builder: (context, state) {
          return DropdownButton<String?>(
            value: state.selectedTime,
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(AppStrings.anyTime).tr(),
              ),
              ...TimeFilterTypes.values.map(
                (t) =>
                    DropdownMenuItem(value: t.value, child: Text(t.name).tr()),
              ),
            ],
            onChanged: (value) {
              _cubit.changeSelectedTime(context, value);
            },
            dropdownColor: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12.r),
          );
        },
      ),
    );
  }

  Widget _buildDataTable(LogsState state) {
    return DataTable(
      columns: [
        DataColumn(label: Text(AppStrings.user).tr()),
        DataColumn(label: Text(AppStrings.event).tr()),
        DataColumn(label: Text(AppStrings.ipAddress).tr()),
        DataColumn(label: Text(AppStrings.method).tr()),
        DataColumn(label: Text(AppStrings.date).tr()),
      ],
      rows:
          state.logsModel!.logModels.map((log) {
            return DataRow(
              cells: [
                DataCell(Text(log.user.username)),
                DataCell(Text(log.event).tr()),
                DataCell(Text(log.ip)),
                DataCell(Text(log.method)),
                DataCell(Text(_formatDate(log.createdAt))),
              ],
            );
          }).toList(),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat.yMd().add_jm().format(date);
  }

  void _exportToExcel() {
    final logs = _cubit.state.logsModel?.logModels;
    if (logs == null || logs.isEmpty) {
      AppToast.show(
        context: context,
        type: AppToastType.info,
        description: AppStrings.noDataToExport,
      );
      return;
    }

    final workbook = xlsio.Workbook();
    final sheet = workbook.worksheets[0];
    sheet.name = AppStrings.activityLogs;

    // Headers
    sheet.getRangeByName('A1').setText(AppStrings.user.tr());
    sheet.getRangeByName('B1').setText(AppStrings.event.tr());
    sheet.getRangeByName('C1').setText(AppStrings.ipAddress.tr());
    sheet.getRangeByName('D1').setText(AppStrings.method.tr());
    sheet.getRangeByName('E1').setText(AppStrings.date.tr());

    sheet.getRangeByName('A1:E1').cellStyle.bold = true;

    // Data
    for (int i = 0; i < logs.length; i++) {
      final log = logs[i];
      sheet.getRangeByIndex(i + 2, 1).setText(log.user.username);
      sheet.getRangeByIndex(i + 2, 2).setText(log.event.tr());
      sheet.getRangeByIndex(i + 2, 3).setText(log.ip);
      sheet.getRangeByIndex(i + 2, 4).setText(log.method);
      sheet.getRangeByIndex(i + 2, 5).setText(_formatDate(log.createdAt));
    }

    sheet.getRangeByName('A1:E${logs.length + 1}').autoFitColumns();

    // Save and download for web
    final bytes = workbook.saveAsStream();
    final buffer = Uint8List.fromList(bytes).buffer.toJS;
    workbook.dispose();
    final blob = web.Blob(
      JSArray.withLength(1)..[0] = buffer,
      web.BlobPropertyBag(
        type:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      ),
    );
    final url = web.URL.createObjectURL(blob);
    web.HTMLAnchorElement()
      ..href = url
      ..setAttribute(
        'download',
        'activity_logs-${_formatDate(DateTime.now())}.xlsx',
      )
      ..click();
    web.URL.revokeObjectURL(url);
  }
}

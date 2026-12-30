import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/src/yuhu_table_controller.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/src/yuhu_table_layout.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/src/yuhu_table_rows_generator.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/src/yuhu_table_style.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/table_column.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/table_data.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/yuhu_table_header_draggable.dart';
import 'package:flx_core_flutter/features/yuhu_table/presentation/yuhu_table_section.dart';
import 'package:flx_core_flutter/src/app/view/widget/data_table/widget/data_table_keyboard_hover.dart';
import 'package:flx_core_flutter/src/app/view/widget/f_drop_down/f_drop_down_status.dart';
import 'package:screen_identifier/screen_identifier.dart';

class YuhuTable<T> extends StatefulWidget {
  const YuhuTable({
    required this.data,
    required this.columns,
    super.key,
    this.width,
    this.rowsPerPage,
    this.rowHeight = 48,
    this.bodyHeight,
    this.status = Status.loaded,
    this.onSort,
    this.onSelectChanged,
    this.initialSortColumnIndex,
    this.initialSortAscending,
    this.freezeFirstColumn = false,
    this.freezeLastColumn = false,
    this.expand = true,
    this.disableModify = false,
    this.headerColor,
    this.stripedColor,
    this.defaultSelectAll = false,
    this.initialSelected,
    this.rowColorBuilder,
  });

  final List<T> data;
  final List<TableColumn<T>> columns;
  final double? width;
  final int? rowsPerPage;
  final double rowHeight;
  final double? bodyHeight;
  final Status status;
  final void Function(int, bool)? onSort;
  final void Function(List<T>)? onSelectChanged;
  final int? initialSortColumnIndex;
  final bool? initialSortAscending;
  final bool freezeFirstColumn;
  final bool freezeLastColumn;
  final bool expand;
  final bool disableModify;
  final Color? headerColor;
  final Color? stripedColor;
  final bool defaultSelectAll;
  final List<T>? initialSelected;
  final Color? Function(T item, int rowIndex)? rowColorBuilder;

  @override
  State<YuhuTable<T>> createState() => _YuhuTableState<T>();
}

class _YuhuTableState<T> extends State<YuhuTable<T>> {
  late final YuhuTableController<T> _controller;

  @override
  void initState() {
    super.initState();
    _controller = YuhuTableController<T>();
    _controller.init(
      widget.columns,
      initialSortColumnIndex: widget.initialSortColumnIndex,
      initialSortAscending: widget.initialSortAscending,
      freezeFirstColumn: widget.freezeFirstColumn,
      freezeLastColumn: widget.freezeLastColumn,
      onSyncScroll: () => _controller.syncScroll(_controller.vMiddleController),
    );
    if (widget.initialSelected != null) {
      _controller.selected.addAll(widget.initialSelected!);
    } else if (widget.defaultSelectAll && widget.data.isNotEmpty) {
      _controller.selected.addAll(widget.data);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onSelectChanged?.call(List.from(_controller.selected));
        }
      });
    }
    _controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant YuhuTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.update(
      columns: widget.columns,
      oldColumns: oldWidget.columns,
      initialSortColumnIndex: widget.initialSortColumnIndex,
      oldInitialSortColumnIndex: oldWidget.initialSortColumnIndex,
      initialSortAscending: widget.initialSortAscending,
      oldInitialSortAscending: oldWidget.initialSortAscending,
      freezeFirstColumn: widget.freezeFirstColumn,
      oldFreezeFirstColumn: oldWidget.freezeFirstColumn,
      freezeLastColumn: widget.freezeLastColumn,
      oldFreezeLastColumn: oldWidget.freezeLastColumn,
    );
    if (widget.initialSelected != null &&
        (oldWidget.initialSelected == null ||
            oldWidget.initialSelected != widget.initialSelected)) {
      _controller.selected
        ..clear()
        ..addAll(widget.initialSelected!);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onSelectChanged?.call(List.from(_controller.selected));
        }
      });
    } else if (widget.defaultSelectAll &&
        (oldWidget.data.isEmpty || oldWidget.data != widget.data) &&
        widget.data.isNotEmpty) {
      _controller.selected
        ..clear()
        ..addAll(widget.data);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onSelectChanged?.call(List.from(_controller.selected));
        }
      });
    }
    if (_controller.hoveredRowIndex != null &&
        _controller.hoveredRowIndex! >= _displayRowCount) {
      _controller.hoveredRowIndex = null;
    }
  }

  int get _displayRowCount {
    final rowsPerPage = widget.rowsPerPage;
    if (rowsPerPage != null && rowsPerPage > widget.data.length) {
      return rowsPerPage;
    }
    return widget.data.length;
  }

  void _handleKeyboardHover(int? index) {
    _controller.hoveredRowIndex = index;
    if (index == null) return;
    final scrollController = _controller.vMiddleController;
    if (!scrollController.hasClients) return;

    final rowTop = index * widget.rowHeight;
    final rowBottom = rowTop + widget.rowHeight;
    final position = scrollController.position;
    final offset = position.pixels;
    final viewport = position.viewportDimension;

    if (rowTop < offset) {
      scrollController.jumpTo(rowTop.clamp(0.0, position.maxScrollExtent));
    } else if (rowBottom > offset + viewport) {
      scrollController.jumpTo(
        (rowBottom - viewport).clamp(0.0, position.maxScrollExtent),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = YuhuTableStyle(
      context,
      customHeaderColor: widget.headerColor,
      customStripedColor: widget.stripedColor,
    );

    return ScreenIdentifierBuilder(
      builder: (context, screenIdentifier) {
        final isSmall =
            screenIdentifier.conditions(md: false, sm: true) == true ||
                MediaQuery.sizeOf(context).width < 1000;

        final leftPinnedEntries = _controller.getFilteredEntries(
          widget.columns,
          isSmall,
          isPinnedLeft: true,
        );
        final centerPinnedEntries = _controller.getFilteredEntries(
          widget.columns,
          isSmall,
        );
        final rightPinnedEntries = _controller.getFilteredEntries(
          widget.columns,
          isSmall,
          isPinnedRight: true,
        );

        final startWidth = _controller.calculateWidth(leftPinnedEntries, false);
        final endWidth = _controller.calculateWidth(rightPinnedEntries, false);
        final totalCenterWidth = _controller.calculateWidth(
          centerPinnedEntries,
          widget.onSelectChanged != null,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final maxScrollWidth =
                (maxWidth - startWidth - endWidth).clamp(0.0, double.infinity);
            final actualScrollWidth =
                totalCenterWidth.clamp(0.0, maxScrollWidth);
            final totalTableWidth = startWidth + actualScrollWidth + endWidth;

            final expandWidth = widget.expand
                ? (totalCenterWidth < maxScrollWidth
                    ? maxScrollWidth
                    : totalCenterWidth)
                : totalCenterWidth;

            Widget? statusIndicator;
            if (widget.status == Status.progress) {
              statusIndicator = const CupertinoActivityIndicator();
            } else if (widget.status == Status.error) {
              statusIndicator = const Icon(Icons.error, color: Colors.red);
            }

            final tableLayout = YuhuTableLayout(
              startWidth: startWidth,
              endWidth: endWidth,
              actualScrollWidth:
                  widget.expand ? maxScrollWidth : actualScrollWidth,
              totalCenterWidth: expandWidth,
              totalTableWidth: widget.expand
                  ? (startWidth + maxScrollWidth + endWidth)
                  : totalTableWidth,
              decoration: style.containerDecoration,
              horizontalScrollController:
                  _controller.horizontalScrollController,
              statusIndicator: statusIndicator,
              centerTable: _buildSection(
                entries: centerPinnedEntries,
                vController: _controller.vMiddleController,
                showScrollbar: rightPinnedEntries.isEmpty,
                availableWidth: expandWidth,
                style: style,
              ),
              leftPinnedTable: leftPinnedEntries.isNotEmpty
                  ? _buildSection(
                      entries: leftPinnedEntries,
                      isPinned: true,
                      vController: _controller.vStartController,
                      showScrollbar: false,
                      style: style,
                    )
                  : null,
              rightPinnedTable: rightPinnedEntries.isNotEmpty
                  ? _buildSection(
                      entries: rightPinnedEntries,
                      isPinned: true,
                      isRightSection: true,
                      vController: _controller.vEndController,
                      showScrollbar: true,
                      style: style,
                    )
                  : null,
            );

            return DataTableKeyboardHover(
              rowCount: _displayRowCount,
              hoveredRowIndex: _controller.hoveredRowIndex,
              onHoveredRowChanged: _handleKeyboardHover,
              child: tableLayout,
            );
          },
        );
      },
    );
  }

  Widget _buildSection({
    required List<(int, TableColumn<T>)> entries,
    required ScrollController? vController,
    required YuhuTableStyle style,
    bool isPinned = false,
    bool isRightSection = false,
    bool showScrollbar = true,
    double? availableWidth,
  }) {
    final columnWidths = <int, TableColumnWidth>{};
    final hasFlex = entries.any((e) => e.$2.flex != null);
    final shouldExpand = widget.expand && !isPinned && availableWidth != null;

    if (!isPinned && widget.onSelectChanged != null) {
      columnWidths[0] = const FixedColumnWidth(80);
    }

    for (var i = 0; i < entries.length; i++) {
      final columnIndex =
          widget.onSelectChanged != null && !isPinned ? i + 1 : i;
      final index = entries[i].$1;
      final column = entries[i].$2;
      final width = _controller.columnWidths[index] ?? column.width ?? 100.0;
      final isManuallyResized =
          _controller.manuallyResizedColumns.contains(index);

      if (isManuallyResized) {
        columnWidths[columnIndex] = FixedColumnWidth(width);
      } else if (shouldExpand) {
        if (column.flex != null) {
          columnWidths[columnIndex] = FlexColumnWidth(column.flex!.toDouble());
        } else if (!hasFlex && column.width == null) {
          columnWidths[columnIndex] = const FlexColumnWidth();
        } else {
          columnWidths[columnIndex] = FixedColumnWidth(width);
        }
      } else {
        columnWidths[columnIndex] = FixedColumnWidth(width);
      }
    }

    final headers = <Widget>[];

    if (!isPinned && widget.onSelectChanged != null) {
      final allSelected = widget.data.isNotEmpty &&
          widget.data.every((item) => _controller.selected.contains(item));
      final anySelected =
          widget.data.any((item) => _controller.selected.contains(item));
      final isChecked = allSelected ? true : (anySelected ? null : false);

      headers.add(
        TableData(
          height: 48,
          alignment: Alignment.center,
          borderSide: style.borderSide,
          showRightBorder: true,
          child: Checkbox(
            tristate: true,
            value: isChecked,
            onChanged: (bool? value) {
              if (allSelected) {
                _controller.deselectAll(widget.onSelectChanged);
              } else {
                _controller.selectAll(widget.data, widget.onSelectChanged);
              }
            },
          ),
        ),
      );
    }

    headers.addAll(
      entries.map((entry) {
        final index = entry.$1;
        final column = entry.$2;
        return YuhuTableDraggableHeader<T>(
          index: index,
          column: column,
          isSort: _controller.sortIndex == index,
          ascending: _controller.ascending,
          pinnedPosition: _controller.pinnedLeft.contains(index)
              ? TablePinPosition.left
              : (_controller.pinnedRight.contains(index)
                  ? TablePinPosition.right
                  : TablePinPosition.none),
          currentWidth:
              _controller.columnWidths[index] ?? column.width ?? 100.0,
          headerDecoration: style.headerDecoration,
          disableModify: widget.disableModify,
          onPinnedPositionChanged: (p) => _controller.togglePin(index, p),
          onColorChanged: (color) =>
              _controller.updateColumnColor(index, color),
          onResizing: (delta) => _controller.updateColumnWidth(index, delta),
          onTap: widget.disableModify
              ? null
              : () {
                  if (column.sortNum == null && column.sortString == null) {
                    widget.onSort?.call(index, !_controller.ascending);
                  } else {
                    if (_controller.sortIndex != index) {
                      _controller.sortIndex = index;
                      _controller.ascending = true;
                    } else {
                      _controller.ascending = !_controller.ascending;
                    }
                  }
                },
          onDrop: (fromIndex) => _controller.reorderColumns(fromIndex, index),
        );
      }).toList(),
    );

    final rows = YuhuTableRowsGenerator.generate<T>(
      data: widget.data,
      entries: entries,
      rowHeight: widget.rowHeight,
      rowsPerPage: widget.rowsPerPage,
      baseColor: style.theme.cardColor,
      stripedColor: style.stripedColor,
      hoverColor: style.hoverColor,
      borderSide: style.borderSide,
      hoveredRowIndex: _controller.hoveredRowIndex,
      columnColors: _controller.columnColors,
      enableHoverEffect: true,
      rowColorBuilder: widget.rowColorBuilder,
      onHoverEnter: (int rowIndex) => _controller.hoveredRowIndex = rowIndex,
      onHoverExit: () => _controller.hoveredRowIndex = null,
      selectionCheckboxBuilder: widget.onSelectChanged == null
          ? null
          : (rowIndex, item) => TableData(
                height: widget.rowHeight,
                alignment: Alignment.center,
                borderSide: style.borderSide,
                showRightBorder: true,
                child: Checkbox(
                  key: ValueKey('checkbox_$rowIndex'),
                  value: _controller.selected.contains(item),
                  onChanged: (value) =>
                      _controller.handleSelection(item, widget.onSelectChanged),
                ),
              ),
      selectionEmptyBuilder: widget.onSelectChanged == null
          ? null
          : (rowIndex) => TableData(
                height: widget.rowHeight,
                alignment: Alignment.center,
                borderSide: style.borderSide,
                showRightBorder: true,
                child: Container(),
              ),
      isPinned: isPinned,
    );

    return SizedBox(
      width: shouldExpand ? availableWidth : null,
      child: YuhuTableSection(
        columnWidths: columnWidths,
        headers: headers,
        rows: rows,
        borderSide: style.borderSide,
        headerDecoration: style.headerDecoration,
        bodyHeight: widget.bodyHeight,
        vController: vController,
        showScrollbar: showScrollbar,
        alignment:
            isRightSection ? Alignment.centerRight : Alignment.centerLeft,
        decoration: isPinned
            ? BoxDecoration(
                color: style.theme.cardColor,
                border: Border(
                  left: isRightSection ? style.borderSide : BorderSide.none,
                  right: !isRightSection ? style.borderSide : BorderSide.none,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .04),
                    blurRadius: 10,
                    offset: Offset(isRightSection ? -4 : 4, 0),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

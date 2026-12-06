; RUN: llc -mtriple=x86_64-pc-windows-msvc -O3 -function-sections -function-splitting=all -filetype=obj %s -o %t.obj
; RUN: llvm-readobj --codeview --unwind %t.obj | FileCheck %s

declare void @cold_error_handler(i64)
declare i64 @hot_helper(i64)

define i64 @hot_func_dbg(i64 %x) !dbg !10 !prof !24 !section_prefix !25 {
entry:
  #dbg_value(i64 %x, !38, !DIExpression(), !15)
  %cmp = icmp eq i64 %x, 0, !dbg !15
  br i1 %cmp, label %cold_err, label %hot_path, !dbg !15, !prof !26

hot_path:
  %r = call i64 @hot_helper(i64 %x), !dbg !16
  #dbg_value(i64 %r, !39, !DIExpression(), !17)
  %res = add i64 %r, 42, !dbg !17
  ret i64 %res, !dbg !17

cold_err:
  #dbg_value(i64 %x, !39, !DIExpression(), !18)
  call void @cold_error_handler(i64 %x), !dbg !18
  ret i64 -1, !dbg !19
}

; CHECK: RuntimeFunction {
; CHECK:   StartAddress: hot_func_dbg
; CHECK: RuntimeFunction {
; CHECK:   StartAddress: hot_func_dbg.cold
; CHECK:   Flags [ (0x4)
; CHECK:     ChainInfo (0x4)
; CHECK:   ]
; CHECK:   Chained {
; CHECK:     StartAddress: hot_func_dbg
; CHECK: CodeViewTypes [
; CHECK:   Name: hot_func_dbg

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!3, !4, !20}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang", isOptimized: true, runtimeVersion: 0, emissionKind: FullDebug)
!1 = !DIFile(filename: "test.c", directory: "C:\\tmp")
!3 = !{i32 2, !"CodeView", i32 1}
!4 = !{i32 2, !"Debug Info Version", i32 3}
!10 = distinct !DISubprogram(name: "hot_func_dbg", scope: !1, file: !1, line: 1, type: !11, scopeLine: 1, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition | DISPFlagOptimized, unit: !0)
!11 = !DISubroutineType(types: !12)
!12 = !{!13, !13}
!13 = !DIBasicType(name: "long long", size: 64, encoding: DW_ATE_signed)
!14 = distinct !DILexicalBlock(scope: !10, file: !1, line: 4, column: 3)
!15 = !DILocation(line: 2, column: 7, scope: !10)
!16 = !DILocation(line: 3, column: 12, scope: !10)
!17 = !DILocation(line: 3, column: 3, scope: !10)
!18 = !DILocation(line: 5, column: 5, scope: !14)
!19 = !DILocation(line: 6, column: 5, scope: !14)
!38 = !DILocalVariable(name: "x", arg: 1, scope: !10, file: !1, line: 1, type: !13)
!39 = !DILocalVariable(name: "r", scope: !14, file: !1, line: 4, type: !13)

!20 = !{i32 1, !"ProfileSummary", !21}
!21 = !{!22, !23, !27, !28, !29, !30, !31, !32}
!22 = !{!"ProfileFormat", !"InstrProf"}
!23 = !{!"TotalCount", i64 1000000}
!27 = !{!"MaxCount", i64 100000}
!28 = !{!"MaxInternalCount", i64 100000}
!29 = !{!"MaxFunctionCount", i64 100000}
!30 = !{!"NumCounts", i64 10}
!31 = !{!"NumFunctions", i64 1}
!32 = !{!"DetailedSummary", !33}
!33 = !{!34, !35, !36, !37}
!34 = !{i32 10000, i64 100000, i32 1}
!35 = !{i32 999000, i64 1000, i32 1}
!36 = !{i32 999950, i64 10, i32 1}
!37 = !{i32 999999, i64 1, i32 1}
!24 = !{!"function_entry_count", i64 100000}
!25 = !{!"function_section_prefix", !"hot"}
!26 = !{!"branch_weights", i32 0, i32 100000}

; RUN: llc -mtriple=x86_64-pc-windows-msvc -O3 -function-sections -function-splitting=all -filetype=obj %s -o %t.mfs.obj
; RUN: llvm-readobj --sections --unwind %t.mfs.obj | FileCheck %s --check-prefix=MFS
; RUN: llvm-objdump -d -r %t.mfs.obj | FileCheck %s --check-prefix=MFS-DIS
; RUN: llc -mtriple=x86_64-pc-windows-msvc -O3 -function-sections -basic-block-sections=all -filetype=obj %s -o %t.bbs.obj
; RUN: llvm-readobj --unwind %t.bbs.obj | FileCheck %s --check-prefix=BBS
; RUN: llc -mtriple=x86_64-pc-windows-gnu -O3 -function-sections -function-splitting=all -filetype=obj %s -o %t.gnu.obj
; RUN: llvm-readobj --sections --unwind %t.gnu.obj | FileCheck %s --check-prefix=MFS

declare void @cold_error_handler(i64)
declare i64 @hot_helper(i64)

define i64 @hot_func(i64 %x) !prof !14 !section_prefix !15 {
entry:
  %cmp = icmp eq i64 %x, 0
  br i1 %cmp, label %cold_err, label %hot_path, !prof !16

hot_path:
  %r = call i64 @hot_helper(i64 %x)
  %res = add i64 %r, 42
  ret i64 %res

cold_err:
  call void @cold_error_handler(i64 %x)
  ret i64 -1
}

declare i32 @__CxxFrameHandler3(...)
declare void @may_throw()

; Functions with WinEH funclets must not be split on COFF.
define void @eh_funclet_func(i1 %cond) personality ptr @__CxxFrameHandler3 !prof !14 !section_prefix !15 {
entry:
  br i1 %cond, label %hot_call, label %cold_call, !prof !16

hot_call:
  invoke void @may_throw()
          to label %exit unwind label %catch.dispatch

cold_call:
  call void @cold_error_handler(i64 0)
  ret void

catch.dispatch:
  %cs = catchswitch within none [label %catch] unwind to caller

catch:
  %cp = catchpad within %cs [ptr null, i32 64, ptr null]
  catchret from %cp to label %exit

exit:
  ret void
}

; MFS: Name: .text$hot
; MFS: Name: .text$unlikely
; MFS: RuntimeFunction {
; MFS:   StartAddress: hot_func
; MFS:   Flags [ (0x0)
; MFS: }
; MFS: RuntimeFunction {
; MFS:   StartAddress: hot_func.cold
; MFS:   Flags [ (0x4)
; MFS:     ChainInfo (0x4)
; MFS:   ]
; MFS:   PrologSize: 0
; MFS:   Chained {
; MFS:     StartAddress: hot_func
; MFS:   }
; MFS: }

; MFS-DIS: Disassembly of section .text$hot:
; MFS-DIS: <hot_func>:
; MFS-DIS: IMAGE_REL_AMD64_REL32 hot_func.cold
; MFS-DIS: Disassembly of section .text$unlikely:
; MFS-DIS: <hot_func.cold>:
; MFS-DIS: IMAGE_REL_AMD64_REL32 cold_error_handler
; MFS-DIS-NOT: <eh_funclet_func.cold>:

; BBS: StartAddress: hot_func
; BBS: Flags [ (0x0)
; BBS: StartAddress: hot_func.__part.
; BBS: Flags [ (0x4)
; BBS:   ChainInfo (0x4)
; BBS: Chained {
; BBS:   StartAddress: hot_func

!llvm.module.flags = !{!0}
!0 = !{i32 1, !"ProfileSummary", !1}
!1 = !{!2, !3, !4, !5, !6, !7, !8, !9}
!2 = !{!"ProfileFormat", !"InstrProf"}
!3 = !{!"TotalCount", i64 1000000}
!4 = !{!"MaxCount", i64 100000}
!5 = !{!"MaxInternalCount", i64 100000}
!6 = !{!"MaxFunctionCount", i64 100000}
!7 = !{!"NumCounts", i64 10}
!8 = !{!"NumFunctions", i64 1}
!9 = !{!"DetailedSummary", !10}
!10 = !{!11, !12, !13, !17}
!11 = !{i32 10000, i64 100000, i32 1}
!12 = !{i32 999000, i64 1000, i32 1}
!13 = !{i32 999950, i64 10, i32 1}
!17 = !{i32 999999, i64 1, i32 1}
!14 = !{!"function_entry_count", i64 100000}
!15 = !{!"function_section_prefix", !"hot"}
!16 = !{!"branch_weights", i32 0, i32 100000}

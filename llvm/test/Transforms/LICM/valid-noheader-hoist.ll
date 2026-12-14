; RUN: opt -passes=licm -disable-licm-promotion -verify-memoryssa -S < %s | FileCheck %s

@observed = global i32 0, align 4

define i32 @valid_nonheader_hoist() {
; CHECK-LABEL: define i32 @valid_nonheader_hoist(
; CHECK:       entry:
; CHECK:         %value = load i32, ptr %p
; CHECK:         br label %loop
; CHECK:       read:
; CHECK-NOT:     load i32, ptr %p
; CHECK:         store volatile i32 %value, ptr @observed
entry:
  %p = alloca i32, align 4
  store i32 42, ptr %p, align 4
  br label %loop

loop:
  %i = phi i32 [ 0, %entry ], [ %next, %read ]
  %done = icmp eq i32 %i, 3
  br i1 %done, label %exit, label %read

read:
  %value = load i32, ptr %p, align 4, !invariant.group !0
  store volatile i32 %value, ptr @observed, align 4
  store i32 42, ptr %p, align 4
  %next = add nuw nsw i32 %i, 1
  br label %loop

exit:
  %result = load volatile i32, ptr @observed, align 4
  ret i32 %result
}

!0 = !{}

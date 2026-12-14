
; RUN: opt -passes=licm -disable-licm-promotion -verify-memoryssa -S < %s | FileCheck %s

@observed = global i32 0, align 4

; A conditionally executed invariant.group load may observe a different
; value from the one present on entry to the loop.

define i32 @conditional_load() {
; CHECK-LABEL: define i32 @conditional_load(
; CHECK:       read:
; CHECK-NEXT:    %value = load i32, ptr %p, align 4, !invariant.group
; CHECK-NEXT:    store volatile i32 %value, ptr @observed, align 4
entry:
  %p = alloca i32, align 4
  store i32 13, ptr %p, align 4
  br label %loop

loop:
  %i = phi i32 [ 0, %entry ], [ %next, %latch ]
  %cond = icmp ne i32 %i, 0
  br i1 %cond, label %read, label %latch

read:
  %value = load i32, ptr %p, align 4, !invariant.group !0
  store volatile i32 %value, ptr @observed, align 4
  br label %latch

latch:
  store i32 42, ptr %p, align 4
  %next = add nuw nsw i32 %i, 1
  %done = icmp eq i32 %next, 3
  br i1 %done, label %exit, label %loop

exit:
  %result = load volatile i32, ptr @observed, align 4
  ret i32 %result
}

!0 = !{}


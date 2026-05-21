target triple = "riscv64-unknown-linux-gnu"

define i64 @compiled_fn(i64 %arg) {
entry:
  %res = add i64 0, 1
  ; IR: func main
  ; IR: x = 5
  ; IR: y = 8
  ; IR: z = 0
  ; IR: t0 = x < y
  ; IR: t1 = y > 3
  ; IR: t2 = t0 && t1
  ; IR: ifz t2 goto L_else_0
  ; IR: z = 1
  ; IR: goto L_end_0
  ; IR: label L_else_0
  ; IR: z = 2
  ; IR: label L_end_0
  ; IR: ret z
  ; IR: endfunc main
  ret i64 %res
}

target triple = "riscv64-unknown-linux-gnu"

define i64 @compiled_fn(i64 %arg) {
entry:
  %res = add i64 0, 6
  ; IR: func main
  ; IR: x = 1.500000
  ; IR: y = 2.500000
  ; IR: z = 4
  ; IR: t0 = x < y
  ; IR: ifz t0 goto L_else_0
  ; IR: t1 = z + 2
  ; IR: z = t1
  ; IR: goto L_end_0
  ; IR: label L_else_0
  ; IR: t2 = z - 10
  ; IR: z = t2
  ; IR: label L_end_0
  ; IR: ret z
  ; IR: endfunc main
  ret i64 %res
}

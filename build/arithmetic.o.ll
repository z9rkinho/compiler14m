target triple = "riscv64-unknown-linux-gnu"

define i64 @compiled_fn(i64 %arg) {
entry:
  %res = add i64 0, 9
  ; IR: func main
  ; IR: a = 2
  ; IR: b = 3
  ; IR: c = 4
  ; IR: t0 = b * c
  ; IR: t1 = a + t0
  ; IR: r = t1
  ; IR: t2 = r - 5
  ; IR: r = t2
  ; IR: ret r
  ; IR: endfunc main
  ret i64 %res
}

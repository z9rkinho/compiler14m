target triple = "riscv64-unknown-linux-gnu"

define i64 @compiled_fn(i64 %arg) {
entry:
  %res = add i64 0, 3
  ; IR: func main
  ; IR: t0 = tuple 1, 2
  ; IR: p = t0
  ; IR: i = 0
  ; IR: s = 0
  ; IR: i = 0
  ; IR: label L_for_0
  ; IR: t1 = i < 3
  ; IR: ifz t1 goto L_endfor_0
  ; IR: t2 = s + i
  ; IR: s = t2
  ; IR: t3 = i + 1
  ; IR: i = t3
  ; IR: goto L_for_0
  ; IR: label L_endfor_0
  ; IR: ret s
  ; IR: endfunc main
  ret i64 %res
}

target triple = "riscv64-unknown-linux-gnu"

define i64 @compiled_fn(i64 %arg) {
entry:
  %res = add i64 0, 10
  ; IR: func main
  ; IR: i = 0
  ; IR: s = 0
  ; IR: i = 0
  ; IR: label L_for_0
  ; IR: t0 = i < 5
  ; IR: ifz t0 goto L_endfor_0
  ; IR: t1 = s + i
  ; IR: s = t1
  ; IR: t2 = i + 1
  ; IR: i = t2
  ; IR: goto L_for_0
  ; IR: label L_endfor_0
  ; IR: ret s
  ; IR: endfunc main
  ret i64 %res
}

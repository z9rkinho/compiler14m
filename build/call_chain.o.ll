target triple = "riscv64-unknown-linux-gnu"

define i64 @compiled_fn(i64 %arg) {
entry:
  %res = add i64 0, 12
  ; IR: func add1
  ; IR: t0 = x + 1
  ; IR: ret t0
  ; IR: endfunc add1
  ; IR: func add2
  ; IR: t1 = call add1
  ; IR: t = t1
  ; IR: t2 = t + 1
  ; IR: ret t2
  ; IR: endfunc add2
  ; IR: func main
  ; IR: t3 = call add2
  ; IR: v = t3
  ; IR: ret v
  ; IR: endfunc main
  ret i64 %res
}

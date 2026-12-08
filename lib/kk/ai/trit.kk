// KK AI v0.2: typed ternary reference kernels (Apache-2.0).
module kk/ai/trit

pub type trit
  TNeg
  TZero
  TPos

pub fun trit-int(t : trit) : int
  match t
    TNeg -> -1
    TZero -> 0
    TPos -> 1

pub fun int-trit(n : int) : maybe<trit>
  match n
    -1 -> Just(TNeg)
    0 -> Just(TZero)
    1 -> Just(TPos)
    _ -> Nothing

// Checked dimensions; no silent zip truncation.
pub fun trit-dot(xs : list<trit>, ys : list<int>) : maybe<int>
  if xs.length != ys.length then Nothing
  else Just(xs.zipwith(ys, fn(t,y) trit-int(t) * y).sum)

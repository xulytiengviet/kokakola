// KK AI v0.2: list-based reference kernels, not optimized tensor storage.
module kk/ai/tensor

import std/num/float64

pub fun dot64(xs : list<float64>, ys : list<float64>) : maybe<float64>
  if xs.length != ys.length then Nothing
  else Just(xs.zipwith(ys, fn(x,y) x*y).foldl(0.0, fn(acc,x) acc+x))

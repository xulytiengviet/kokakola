// kk:cvnss4.0

nhapf kk/ai/trit
nhapf kk/ai/sequence

cogy-kai haml chihj()
  so-kopx trit-dot([TNeg,TZero,TPos], [2,3,9])
    Just(n) -> xadb-zogl(n)
    Nothing -> xadb-zogl("shape error")
  so-kopx trit-dot([TNeg], [2,3])
    Just(n) -> xadb-zogl(n)
    Nothing -> xadb-zogl("shape error")
  so-kopx next-window([2,7,8,3], 3)
    Just((x,y)) -> xadb-zogl(x.sum + y.sum)
    Nothing -> xadb-zogl("window error")

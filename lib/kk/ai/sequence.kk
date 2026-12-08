// KK AI v0.2: checked reference next-token windows.
module kk/ai/sequence

// Callers insert BOS/EOS and handle padding/masks at the dataset boundary.
// Reject negative/zero width; do not cross document boundaries.
pub fun next-window(ids : list<int>, width : int) : maybe<(list<int>, list<int>)>
  if width <= 0 || ids.length <= width then Nothing
  else Just((ids.take(width), ids.drop(1).take(width)))

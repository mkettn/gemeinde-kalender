-- The description of an entry: its headings become bold paragraphs (the headings of the booklet are the
-- months), and it is set with a rule on its left side.
function Div(el)
  if el.classes:includes("description") then
    local blocks = pandoc.walk_block(el, {
      Header = function(h)
        return {pandoc.RawBlock("latex", "\\Needspace{4\\baselineskip}"), pandoc.Para({pandoc.Strong(h.content)})}
      end
    }).content
    local out = {pandoc.RawBlock("latex", "\\begin{leftbar}")}
    for _, b in ipairs(blocks) do out[#out + 1] = b end
    out[#out + 1] = pandoc.RawBlock("latex", "\\end{leftbar}")
    return out
  end
end

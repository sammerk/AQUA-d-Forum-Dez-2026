-- Baut den Footer aus den Dokument-Metadaten (institute, ut-university, lang)
local function esc(s)
  return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function meta_str(meta, key)
  if meta[key] then
    return pandoc.utils.stringify(meta[key])
  end
  return nil
end

function Meta(meta)
  local university = meta_str(meta, "ut-university") or "Eberhard Karls Universität Tübingen"
  local institute = meta_str(meta, "institute")
  local en = meta_str(meta, "lang") == "en"

  local first = esc(university)
  if institute then
    first = first .. " · " .. esc(institute)
  end

  local credit
  if en then
    credit = 'Created with <a href="https://quarto.org">quarto</a> and the ' ..
      '<a href="https://github.com/sammerk/unitue-lumo">unitue</a> format ' ..
      '(inspired by <a href="https://github.com/holtzy/lumo">Lumo</a>).'
  else
    credit = 'Erstellt mit <a href="https://quarto.org">quarto</a> und dem ' ..
      '<a href="https://github.com/sammerk/unitue-lumo">unitue</a>-Format ' ..
      '(inspiriert durch <a href="https://github.com/holtzy/lumo">Lumo</a>).'
  end

  local html = '<footer class="ut-footer">\n' ..
    '  <div class="ut-colorbar-gold"></div>\n' ..
    '  <p>\n    ' .. first .. '<br />\n    ' .. credit .. '\n  </p>\n' ..
    '</footer>\n'

  quarto.doc.include_text("after-body", html)
  return meta
end

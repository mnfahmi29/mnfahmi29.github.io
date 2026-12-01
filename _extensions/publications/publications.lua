--[[
  publications.lua — render a publication list straight from a BibTeX file.

  Usage in any .qmd page:

    {{< publications >}}                       all entries, grouped by year
    {{< publications selected="true" >}}       only entries with keywords = {selected}
    {{< publications file="other.bib" >}}      a different .bib (path from project root)
    {{< publications limit="3" selected="true" >}}

  Standard BibTeX fields are read by Pandoc (author, title, journal, year,
  volume, number, pages, doi, pmid, url, booktitle, school, ...).
  These optional extra fields add buttons/links:

    pdf, code, slides, poster, data, project, pmcid, preprint

  Other optional fields:
    keywords    = {selected}          show on the homepage
    pubstate    = {in preparation}    shown instead of a year (also "submitted", "in press")
    placeholder = {true}              marks an example entry with a visible tag

  The name to highlight in author lists is set in _quarto.yml (pub-highlight).
]]

local function read_file(path)
  local f = io.open(path, "r")
  if not f then return nil end
  local s = f:read("a")
  f:close()
  return s
end

local function esc(s)
  s = tostring(s or "")
  s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;")
  return s
end

local function str(v)
  if v == nil then return nil end
  local s = pandoc.utils.stringify(v)
  if s == "" then return nil end
  return s
end

-- Extract custom fields Pandoc drops, keyed by citation key.
local EXTRA = { "pdf", "code", "slides", "poster", "data", "project", "pmcid",
                "preprint", "pubstate", "placeholder", "video",
                "journal", "booktitle" }

local function raw_extras(text)
  local out = {}
  -- prepend newline so the first entry also matches "\n@"
  -- split the file into entries at every line that starts with "@"
  local src = "\n" .. text .. "\n@"
  local bodies = {}
  local pos = 1
  while true do
    local s1, e1 = src:find("\n%s*@", pos)
    if not s1 then break end
    local s2 = src:find("\n%s*@", e1)
    if not s2 then break end
    table.insert(bodies, src:sub(e1, s2 - 1))
    pos = s2
  end
  for _, body in ipairs(bodies) do
    local key = body:match("^@%w+%s*{%s*([^,%s]+)%s*,")
    if key then
      local fields = {}
      for _, name in ipairs(EXTRA) do
        local v = body:match("[\n,]%s*" .. name .. "%s*=%s*(%b{})")
        if v then v = v:sub(2, -2) else
          v = body:match("[\n,]%s*" .. name .. '%s*=%s*"([^"]*)"')
        end
        if v and v ~= "" then fields[name] = v end
      end
      -- keep the title exactly as written (Pandoc changes capitalisation)
      local t = body:match("[\n,]%s*title%s*=%s*(%b{})")
      if t then
        t = t:sub(2, -2):gsub("[{}]", ""):gsub("\\&", "&"):gsub("%s+", " ")
        fields.rawtitle = t
      end
      out[key] = fields
    end
  end
  return out
end

local function initials(given)
  if not given then return "" end
  local s = ""
  for part in given:gmatch("[^%s%-%.]+") do
    s = s .. part:sub(1, 1):upper()
  end
  return s
end

local function format_authors(authors, highlight)
  if not authors then return "" end
  local names = {}
  for _, a in ipairs(authors) do
    local name
    local lit = str(a.literal)
    if lit then
      name = esc(lit)
    else
      local family = str(a.family) or ""
      local given = str(a.given)
      local prefix = str(a["non-dropping-particle"]) or str(a["dropping-particle"])
      if prefix then family = prefix .. " " .. family end
      name = esc(family .. (given and (" " .. initials(given)) or ""))
      if highlight and highlight ~= "" and family:lower() == highlight:lower() then
        name = '<span class="me">' .. name .. '</span>'
      end
    end
    table.insert(names, name)
  end
  if #names > 8 then
    -- keep it readable: first 6, ..., last
    local short = {}
    for i = 1, 6 do table.insert(short, names[i]) end
    table.insert(short, "…")
    table.insert(short, names[#names])
    names = short
  end
  return table.concat(names, ", ")
end

local TYPE_LABEL = {
  ["paper-conference"] = "Conference",
  ["thesis"] = "Thesis",
  ["speech"] = "Presentation",
  ["report"] = "Report",
  ["manuscript"] = "Manuscript",
  ["chapter"] = "Chapter",
  ["book"] = "Book",
  ["patent"] = "IP",
  ["dataset"] = "Dataset",
  ["software"] = "Software",
  ["post"] = "Preprint",
  ["article"] = "Preprint",
}

local function venue(r, extra)
  local parts = {}
  local rawc = extra and (extra.journal or extra.booktitle)
  if rawc then rawc = rawc:gsub("[{}]", "") end
  local container = rawc or str(r["container-title"]) or str(r["event-title"]) or str(r["collection-title"])
  if container then
    table.insert(parts, "<em>" .. esc(container) .. "</em>")
  end
  local vol = str(r.volume)
  local iss = str(r.issue)
  local pg = str(r.page)
  local vi = ""
  if vol then vi = vol end
  if iss then vi = vi .. "(" .. iss .. ")" end
  if pg then vi = vi .. (vi ~= "" and ":" or "") .. pg end
  if vi ~= "" then table.insert(parts, esc(vi)) end
  if not container then
    local pub = str(r.publisher)
    if pub then table.insert(parts, esc(pub)) end
  end
  local genre = str(r.genre)
  if genre and r.type == "thesis" then table.insert(parts, esc(genre)) end
  return table.concat(parts, ", ")
end

local function year_of(r, extra)
  if extra.pubstate then return extra.pubstate end
  local y = str(r.issued)
  if y then
    local four = y:match("%d%d%d%d")
    if four then return four end
    return y
  end
  return "Undated"
end

local function link(href, label)
  return '<a href="' .. esc(href) .. '">' .. label .. '</a>'
end

local function render_entry(r, extra, highlight)
  local h = {}
  local title = extra.rawtitle or str(r.title) or "Untitled"
  local main_url = (r.doi and ("https://doi.org/" .. str(r.doi))) or str(r.url) or extra.project
  local t = esc(title)
  table.insert(h, '<li>')
  table.insert(h, '<span class="pub-title">' .. t)
  local tl = TYPE_LABEL[r.type]
  if tl then table.insert(h, '<span class="pub-type">' .. tl .. '</span>') end
  if extra.placeholder then
    table.insert(h, '<span class="placeholder-tag">Example — replace</span>')
  end
  table.insert(h, '</span>')
  local authors = format_authors(r.author, highlight)
  if authors ~= "" then
    table.insert(h, '<span class="pub-authors">' .. authors .. '</span>')
  end
  local v = venue(r, extra)
  if v ~= "" then table.insert(h, '<span class="pub-venue">' .. v .. '</span>') end

  local links = {}
  local doi = str(r.doi)
  if doi then table.insert(links, link("https://doi.org/" .. doi, "DOI")) end
  local pmid = str(r.pmid) or str(r.PMID)
  if pmid then table.insert(links, link("https://pubmed.ncbi.nlm.nih.gov/" .. pmid .. "/", "PubMed")) end
  if extra.pmcid then table.insert(links, link("https://www.ncbi.nlm.nih.gov/pmc/articles/" .. extra.pmcid .. "/", "PMC")) end
  if extra.preprint then table.insert(links, link(extra.preprint, "Preprint")) end
  if extra.pdf then table.insert(links, link(extra.pdf, "PDF")) end
  if extra.slides then table.insert(links, link(extra.slides, "Slides")) end
  if extra.poster then table.insert(links, link(extra.poster, "Poster")) end
  if extra.code then table.insert(links, link(extra.code, "Code")) end
  if extra.data then table.insert(links, link(extra.data, "Data")) end
  if extra.video then table.insert(links, link(extra.video, "Video")) end
  if extra.project then table.insert(links, link(extra.project, "Project")) end
  local url = str(r.url)
  if url and not doi then table.insert(links, link(url, "Link")) end
  if #links > 0 then
    table.insert(h, '<span class="pub-links">' .. table.concat(links, "") .. '</span>')
  end
  table.insert(h, '</li>')
  return table.concat(h, "\n")
end

local function has_keyword(r, word)
  local kw = str(r.keyword)
  if not kw then return false end
  for k in kw:gmatch("[^,;]+") do
    if k:match("^%s*(.-)%s*$"):lower() == word then return true end
  end
  return false
end

return {
  ["publications"] = function(args, kwargs, meta)
    local file = str(kwargs["file"]) or "publications/publications.bib"
    local selected = str(kwargs["selected"]) == "true"
    local limit = tonumber(str(kwargs["limit"]) or "")
    local grouped = str(kwargs["group"])
    if grouped == nil then grouped = not selected else grouped = (grouped == "true") end
    local highlight = str(meta["pub-highlight"]) or ""

    local root = (quarto.project and quarto.project.directory) or "."
    local path = root .. "/" .. file
    local text = read_file(path)
    if not text then
      return pandoc.RawBlock("html", '<p class="muted">Could not read ' .. esc(file) .. '.</p>')
    end

    local refs = pandoc.read(text, "bibtex").meta.references or {}
    local extras = raw_extras(text)

    -- collect, preserving file order within a year
    local items = {}
    for i, r in ipairs(refs) do
      local id = str(r.id)
      local extra = extras[id] or {}
      if (not selected) or has_keyword(r, "selected") then
        table.insert(items, { r = r, extra = extra, year = year_of(r, extra), order = i })
      end
    end

    -- non-numeric years (in preparation, submitted…) first, then newest first
    table.sort(items, function(a, b)
      local ya, yb = tonumber(a.year), tonumber(b.year)
      if ya == nil and yb ~= nil then return true end
      if yb == nil and ya ~= nil then return false end
      if ya and yb and ya ~= yb then return ya > yb end
      return a.order < b.order
    end)

    if limit then
      local cut = {}
      for i = 1, math.min(limit, #items) do cut[i] = items[i] end
      items = cut
    end

    local html = {}
    if grouped then
      local current = nil
      for _, it in ipairs(items) do
        if it.year ~= current then
          if current then table.insert(html, "</ul>") end
          local label = it.year
          if tonumber(label) == nil then label = label:sub(1,1):upper() .. label:sub(2) end
          table.insert(html, '<h2 class="pub-year">' .. esc(label) .. '</h2>')
          table.insert(html, '<ul class="pub-list">')
          current = it.year
        end
        table.insert(html, render_entry(it.r, it.extra, highlight))
      end
      if current then table.insert(html, "</ul>") end
    else
      table.insert(html, '<ul class="pub-list">')
      for _, it in ipairs(items) do
        table.insert(html, render_entry(it.r, it.extra, highlight))
      end
      table.insert(html, "</ul>")
    end
    if #items == 0 then
      return pandoc.RawBlock("html", '<p class="muted">Nothing here yet.</p>')
    end
    return pandoc.RawBlock("html", table.concat(html, "\n"))
  end
}

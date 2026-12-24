require "set"

# Each include is rendered on its own, so UniqueHeadCounter numbers repeated
# headers per file and two includes can both have an "http-request" header.
# This renumbers repeated header ids across the whole page: the first header
# keeps its id, later ones get the next free -N suffix.
HEADER_ID = /<h([1-6]) id='([^']*)'/

def unique_header_ids(page_content)
  taken = page_content.scan(HEADER_ID).map(&:last).to_set
  seen = Set.new

  page_content.gsub(HEADER_ID) do
    level, id = Regexp.last_match(1), Regexp.last_match(2)

    if seen.add?(id)
      next "<h#{level} id='#{id}'"
    end

    base = id.sub(/-\d+\z/, '')
    number = 2
    number += 1 while taken.include?("#{base}-#{number}")
    taken << "#{base}-#{number}"

    "<h#{level} id='#{base}-#{number}'"
  end
end

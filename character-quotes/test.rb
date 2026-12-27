# Run with Ruby and the liquid gem. No network calls or real-time waits.
require 'json'
require 'liquid'
require 'time'
require 'cgi'

source = File.read(File.join(__dir__, 'markup.liquid'))
pack = JSON.parse(File.read(ARGV[0] || File.join(__dir__, 'data.json')))
raise 'Bad clock' unless ['UTC', 'Europe/London'].include?(pack['clock'])
raise 'Bad step' unless [1, 2, 3, 4, 6, 8, 12, 24].include?(pack['hours_per_quote'])
raise 'Empty main collection' if pack['quotes'].empty?
all = pack['quotes'] + pack.fetch('thursday', [])
raise 'Duplicate quote' unless all.map(&:first).uniq.size == all.size
all.each do |text, author, category, source_name, art|
  raise 'Missing field' unless [text, author, category, source_name].all? { |v| v.is_a?(String) && !v.empty? }
  raise 'Missing illustration' if art && !art.empty? && pack.dig('art', art)&.size != 2
end

template = Liquid::Template.parse(source.sub("'now' | date:", 'test_time | date:'), error_mode: :strict)
render = ->(config, time) do
  html = template.render!(config.merge('test_time' => Time.iso8601(time).to_i))
  raise 'Liquid render failed' if html.include?('Liquid error')
  html
end

fixture = pack.merge('clock' => 'Europe/London', 'hours_per_quote' => 1)
fixture['quotes'] = 7.times.map { |i| ["ordinary #{i}", 'A', 'B', 'C', 'book'] }
fixture['thursday'] = 5.times.map { |i| ["special #{i}", 'D', 'E', 'F', 'book'] }
{
  '2026-12-23T23:59:59Z' => 'ordinary', '2026-12-24T00:00:00Z' => 'special',
  '2026-12-24T23:59:59Z' => 'special', '2026-12-25T00:00:00Z' => 'ordinary',
  '2026-07-01T22:59:59Z' => 'ordinary', '2026-07-01T23:00:00Z' => 'special',
  '2026-07-02T22:59:59Z' => 'special', '2026-07-02T23:00:00Z' => 'ordinary'
}.each do |time, expected|
  raise "Wrong collection at #{time}" unless render.call(fixture, time).include?(expected)
end
raise 'UTC clock' unless render.call(fixture.merge('clock'=>'UTC'), '2026-07-01T23:00:00Z').include?('ordinary')
raise 'Disabled Thursday' unless render.call(fixture.merge('thursday'=>[]), '2026-12-24T12:00:00Z').include?('ordinary')
raise 'Empty collection' unless render.call({'quotes'=>[]}, '2026-12-22T12:00:00Z').include?('Add quotes')
raise 'Unescaped text' unless render.call({'quotes'=>[['<i>','A','B','C']]}, '2026-12-22T12:00:00Z').include?('&lt;i&gt;')

anchor = Time.utc(2026, 12, 1)
last = {}
(24 * 14).times do |offset|
  time = anchor + offset * 3600
  html = render.call(fixture, time.iso8601)
  raise 'Wrapped payload mismatch' unless html == render.call({'data'=>fixture}, time.iso8601)
  raise 'Changes in the same hour' unless html == render.call(fixture, (time + 3599).iso8601)
  name = time.thursday? ? 'special' : 'ordinary'
  index = Integer(html.match(/#{name} (\d+)/)[1])
  size = time.thursday? ? 5 : 7
  raise 'Skipped or repeated entry' if last.key?(name) && index != (last[name]+1) % size
  last[name] = index
end
[1, 24].each do |step|
  config = fixture.merge('hours_per_quote'=>step)
  first = render.call(config, anchor.iso8601)
  raise 'Wrong step' unless first == render.call(config, (anchor + 3600*step - 1).iso8601)
  raise 'Did not advance' if first == render.call(config, (anchor + 3600*step).iso8601)
end
all.each do |card|
  html = render.call(pack.merge('quotes'=>[card], 'thursday'=>[]), anchor.iso8601)
  raise 'Card did not render' unless html.include?(CGI.escapeHTML(card.first))
end
puts "OK · #{all.size} cards, two weeks of rotation, Thursday boundaries, escaping and payload formats"

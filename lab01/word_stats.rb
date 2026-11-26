# Завдання 1: статистика слів у рядку

def word_stats(text)
  clean_text = text.gsub(/[^\p{L}\p{N}\s]/, "")
  words = clean_text.split

  count = words.length

  longest = ""
  words.each do |word|
    if word.length > longest.length
      longest = word
    end
  end

  lower_words = []
  words.each do |word|
    lower_words << word.downcase
  end
  unique_count = lower_words.uniq.length

  puts "#{count} слів, найдовше: #{longest}, унікальних: #{unique_count}"
end

puts "Введіть рядок тексту:"
text = gets.chomp
word_stats(text)
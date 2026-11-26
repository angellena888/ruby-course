# Завдання 3: Камінь, ножиці, папір

choices = ["камінь", "ножиці", "папір"]

user_wins = 0
computer_wins = 0
draws = 0
rounds = 0

puts "Гра: Камінь, ножиці, папір"

while true
  puts "\n1 - камінь, 2 - ножиці, 3 - папір, 0 - вихід"
  print "Ваш вибір: "
  number = gets.chomp.to_i

  if number == 0
    break
  end

  if number < 1 || number > 3
    puts "Неправильний вибір, спробуйте ще раз."
    next
  end

  user = choices[number - 1]
  computer = choices.sample
  puts "Ви обрали: #{user}"
  puts "Вибір комп'ютера: #{computer}"

  if user == computer
    puts "Нічия!"
    draws += 1
  elsif (user == "камінь" && computer == "ножиці") ||
        (user == "ножиці" && computer == "папір") ||
        (user == "папір" && computer == "камінь")
    puts "Ви перемогли!"
    user_wins += 1
  else
    puts "Комп'ютер переміг!"
    computer_wins += 1
  end

  rounds += 1

  puts "Статистика"
  puts "Ваші перемоги: #{user_wins}"
  puts "Перемоги комп'ютера: #{computer_wins}"
  puts "Нічиї: #{draws}"
  puts "Зіграно раундів: #{rounds}"
end

puts "\nДякуємо за гру! Підсумок: ви #{user_wins}, комп'ютер #{computer_wins}, нічиї #{draws}, раундів #{rounds}."
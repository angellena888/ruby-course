# Завдання 2: гра "Вгадай число"

def play_game
  secret = rand(1..100)
  attempts = 0
  guessed = false

  puts "Я загадав число від 1 до 100. Спробуй вгадати!"

  while !guessed
    print "Ваше припущення: "
    guess = gets.chomp.to_i
    attempts += 1

    if guess < secret
      puts "Більше"
    elsif guess > secret
      puts "Менше"
    else
      puts "Вгадано!"
      guessed = true
    end
  end

  puts "Ви вгадали число #{secret} за #{attempts} спроб."
end

play_game
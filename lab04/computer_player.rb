require "set"

# Комп'ютерний суперник: стріляє у випадкові клітинки без повторів
class ComputerPlayer
  def initialize
    @used = Set.new   # Set - набір без повторів, тут зберігаємо вже зроблені постріли
  end

  # Повертає нову клітинку [рядок, стовпець], у яку ще не стріляли
  def next_shot
    while true
      row = rand(10)
      col = rand(10)
      shot = [row, col]

      if !@used.include?(shot)
        @used.add(shot)
        return shot
      end
    end
  end
end
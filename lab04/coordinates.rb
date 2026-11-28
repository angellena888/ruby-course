require_relative "errors"

# Модуль для роботи з координатами (наприклад "B5")
module Coordinates
  SIZE = 10
  LETTERS = "ABCDEFGHIJ"

  # Перетворює текст "B5" у пару [рядок, стовпець] = [4, 1]
  # Якщо текст неправильний - викликає помилку
  def self.parse(text)
    if !text.valid_encoding?
      raise InvalidCoordinateError, "використовуйте тільки латинські літери та цифри"
    end

    text = text.strip.upcase

    if text.length < 2 || text.length > 3
      raise InvalidCoordinateError, "координати мають вигляд літера + число, наприклад B5"
    end

    letter = text[0]
    number_text = text[1..-1]

    col = LETTERS.index(letter)
    if col == nil
      raise InvalidCoordinateError, "літера має бути від A до J (латиницею)"
    end

    if number_text.to_i.to_s != number_text
      raise InvalidCoordinateError, "після літери має йти число від 1 до 10"
    end

    number = number_text.to_i
    if number < 1 || number > SIZE
      raise InvalidCoordinateError, "число має бути від 1 до 10"
    end

    [number - 1, col]
  end

  # Перетворює [рядок, стовпець] назад у текст: [4, 1] -> "B5"
  def self.to_text(row, col)
    LETTERS[col] + (row + 1).to_s
  end
end
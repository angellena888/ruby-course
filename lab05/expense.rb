require "date"

# Власна помилка: використовується для неправильного введення та некоректних даних
class ExpenseError < StandardError
end

# Клас "Витрата" + перевірки полів
class Expense
  CATEGORIES = ["food", "transport", "study", "entertainment", "other"]

  attr_reader :id, :date, :amount_in_kopecks, :category, :description

  def initialize(id, date, amount_in_kopecks, category, description)
    @id = id
    @date = date                          # рядок "YYYY-MM-DD"
    @amount_in_kopecks = amount_in_kopecks
    @category = category
    @description = description
  end

  # ---------- Перевірки ----------
  # Кожна перевірка повертає правильне значення або викликає ExpenseError

  def self.check_id(value)
    if !value.is_a?(Integer) || value <= 0
      raise ExpenseError, "id має бути додатним цілим числом"
    end
    value
  end

  def self.check_date(value)
    if !value.is_a?(String) || !value.match?(/\A\d{4}-\d{2}-\d{2}\z/)
      raise ExpenseError, "дата має бути у форматі YYYY-MM-DD"
    end

    year = value[0, 4].to_i
    month = value[5, 2].to_i
    day = value[8, 2].to_i
    if !Date.valid_date?(year, month, day)
      raise ExpenseError, "такої дати не існує в календарі"
    end

    # Дати у форматі YYYY-MM-DD можна порівнювати як звичайні рядки
    value
  end

  def self.check_amount(value)
    if !value.is_a?(Integer) || value <= 0
      raise ExpenseError, "сума має бути додатним цілим числом копійок"
    end
    value
  end

  def self.check_category(value)
    if !CATEGORIES.include?(value)
      raise ExpenseError, "категорія має бути одна з: #{CATEGORIES.join(', ')}"
    end
    value
  end

  def self.check_description(value)
    if !value.is_a?(String)
      raise ExpenseError, "опис має бути текстом"
    end

    text = value.strip
    if text.empty?
      raise ExpenseError, "опис не може бути порожнім"
    end
    if text.length > 200
      raise ExpenseError, "опис занадто довгий (максимум 200 символів)"
    end
    text
  end

  # Створює витрату зі словника (hash), прочитаного з JSON.
  # Поле id передаємо окремо.
  def self.from_hash(data, id)
    if !data.is_a?(Hash)
      raise ExpenseError, "запис має бути об'єктом JSON"
    end

    ["date", "amount_in_kopecks", "category", "description"].each do |key|
      if !data.key?(key)
        raise ExpenseError, "немає поля #{key}"
      end
    end

    Expense.new(
      id,
      check_date(data["date"]),
      check_amount(data["amount_in_kopecks"]),
      check_category(data["category"]),
      check_description(data["description"])
    )
  end

  # 12550 -> "125.50"
  def self.money_text(kopecks)
    format("%d.%02d", kopecks / 100, kopecks % 100)
  end

  def amount_text
    Expense.money_text(@amount_in_kopecks)
  end

  # Перетворює витрату у словник для запису в JSON
  def to_data
    {
      "id" => @id,
      "date" => @date,
      "amount_in_kopecks" => @amount_in_kopecks,
      "category" => @category,
      "description" => @description
    }
  end
end

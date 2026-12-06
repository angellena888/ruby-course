# Лабораторна робота: аналіз успішності студентів
require "csv"

# Щоб українські літери читались правильно
Encoding.default_external = Encoding::UTF_8
$stdin.set_encoding(Encoding::UTF_8)

FILE_NAME = File.join(__dir__, "students.csv")
REPORT_NAME = File.join(__dir__, "report.txt")

# Введення і перевірка

def ask(prompt)
  print prompt
  line = gets
  if line == nil
    exit
  end
  line.strip
end

# Перевіряє оцінку: ціле число від 0 до 100
def check_grade(text)
  begin
    grade = Integer(text.to_s.strip, 10)
  rescue ArgumentError
    raise ArgumentError, "оцінка має бути цілим числом"
  end

  if grade < 0 || grade > 100
    raise ArgumentError, "оцінка має бути від 0 до 100"
  end
  grade
end

# Перевіряє номер запису: ціле число від 1 до max
def check_number(text, max)
  begin
    number = Integer(text.to_s.strip, 10)
  rescue ArgumentError
    raise ArgumentError, "номер має бути цілим числом"
  end

  if number < 1 || number > max
    raise ArgumentError, "номер має бути від 1 до #{max}"
  end
  number
end

# Перевіряє дані запису і повертає його (словник)
def make_record(name, subject, grade_text)
  name = name.to_s.strip
  subject = subject.to_s.strip

  if name.empty?
    raise ArgumentError, "ім'я не може бути порожнім"
  end
  if subject.empty?
    raise ArgumentError, "предмет не може бути порожнім"
  end

  { name: name, subject: subject, grade: check_grade(grade_text) }
end

# Робота з CSV-файлом

# Читає записи з файлу
def load_records(file)
  if !File.exist?(file)
    puts "Файл students.csv не знайдено. Починаємо з порожнього списку."
    return []
  end

  begin
    table = CSV.read(file, headers: true, skip_blanks: true, encoding: "UTF-8")
  rescue CSV::MalformedCSVError => e
    raise ArgumentError, "некоректний формат CSV (#{e.message})"
  rescue SystemCallError => e
    raise ArgumentError, "не вдалося прочитати файл (#{e.message})"
  end

  records = []
  table.each_with_index do |row, index|
    begin
      records << make_record(row["name"], row["subject"], row["grade"])
    rescue ArgumentError => e
      raise ArgumentError, "запис №#{index + 1}: #{e.message}"
    end
  end

  if records.empty?
    puts "Файл порожній, записів немає."
  end
  records
end

# Зберігає записи у файл. Повертає true, якщо вдалось
def save_records(records)
  CSV.open(FILE_NAME, "w", encoding: "UTF-8") do |csv|
    csv << ["name", "subject", "grade"]
    records.each do |record|
      csv << [record[:name], record[:subject], record[:grade]]
    end
  end
  true
rescue SystemCallError
  puts "Помилка: не вдалося зберегти файл."
  false
end

# Розрахунки

def average(numbers)
  sum = 0
  numbers.each do |number|
    sum += number
  end
  sum.to_f / numbers.length
end

# Середній бал для кожного студента (field = :name) або предмета (field = :subject)
def averages_by(records, field)
  groups = {}
  records.each do |record|
    key = record[field]
    if !groups.key?(key)
      groups[key] = []
    end
    groups[key] << record[:grade]
  end

  result = {}
  groups.each do |key, grades|
    result[key] = average(grades)
  end
  result
end

# Повертає ім'я студента з найвищим і з найнижчим середнім балом
def best_and_worst(averages)
  best = nil
  worst = nil
  averages.each do |name, value|
    if best == nil || value > averages[best]
      best = name
    end
    if worst == nil || value < averages[worst]
      worst = name
    end
  end
  [best, worst]
end

def avg_text(number)
  format("%.2f", number)
end

# Виведення

def show_records(records)
  if records.empty?
    puts "Записів ще немає."
    return
  end

  records.each_with_index do |record, index|
    puts "#{index + 1}. #{record[:name]} | #{record[:subject]} | #{record[:grade]}"
  end
end

def show_student_averages(records)
  if records.empty?
    puts "Записів ще немає."
    return
  end

  averages_by(records, :name).each do |name, value|
    puts "#{name}: #{avg_text(value)}"
  end
end

def show_best_and_worst(records)
  if records.empty?
    puts "Записів ще немає."
    return
  end

  averages = averages_by(records, :name)
  best, worst = best_and_worst(averages)
  puts "Найвищий середній бал: #{best} (#{avg_text(averages[best])})"
  puts "Найнижчий середній бал: #{worst} (#{avg_text(averages[worst])})"
end

def show_subject_averages(records)
  if records.empty?
    puts "Записів ще немає."
    return
  end

  averages_by(records, :subject).each do |subject, value|
    puts "#{subject}: #{avg_text(value)}"
  end
end

# Пошук

def search_student(records)
  name = ask("Ім'я студента: ")

  grades = []
  records.each do |record|
    if record[:name].downcase == name.downcase
      puts "#{record[:subject]}: #{record[:grade]}"
      grades << record[:grade]
    end
  end

  if grades.empty?
    puts "Студента не знайдено."
  else
    puts "Середній бал: #{avg_text(average(grades))}"
  end
end

# Додавання, редагування, видалення

def add_grade(records)
  name = ask("Ім'я студента: ")
  subject = ask("Предмет: ")
  grade_text = ask("Оцінка (0-100): ")

  records << make_record(name, subject, grade_text)
  if save_records(records)
    puts "Оцінку додано."
  end
end

def edit_grade(records)
  if records.empty?
    puts "Записів ще немає."
    return
  end

  show_records(records)
  number = check_number(ask("Номер запису: "), records.length)
  grade = check_grade(ask("Нова оцінка (0-100): "))

  records[number - 1][:grade] = grade
  if save_records(records)
    puts "Оцінку змінено."
  end
end

def delete_grade(records)
  if records.empty?
    puts "Записів ще немає."
    return
  end

  show_records(records)
  number = check_number(ask("Номер запису для видалення: "), records.length)

  records.delete_at(number - 1)
  if save_records(records)
    puts "Запис видалено."
  end
end

# Звіт

def make_report(records)
  if records.empty?
    puts "Немає даних для звіту."
    return
  end

  student_averages = averages_by(records, :name)
  best, worst = best_and_worst(student_averages)

  lines = []
  lines << "Статистичний звіт"
  lines << "Кількість записів: #{records.length}"
  lines << "Кількість студентів: #{student_averages.length}"
  lines << ""
  lines << "Середній бал студентів:"
  student_averages.each do |name, value|
    lines << "  #{name}: #{avg_text(value)}"
  end
  lines << ""
  lines << "Найвищий середній бал: #{best} (#{avg_text(student_averages[best])})"
  lines << "Найнижчий середній бал: #{worst} (#{avg_text(student_averages[worst])})"
  lines << ""
  lines << "Середній бал за предметами:"
  averages_by(records, :subject).each do |subject, value|
    lines << "  #{subject}: #{avg_text(value)}"
  end

  report = lines.join("\n")
  puts report

  begin
    File.write(REPORT_NAME, report + "\n", encoding: "UTF-8")
  rescue SystemCallError
    puts "Помилка: не вдалося зберегти report.txt"
  else
    puts "Звіт збережено у файл report.txt"
  end
end

# Меню

def show_menu
  puts
  puts "1 - Показати всіх студентів та оцінки"
  puts "2 - Середній бал кожного студента"
  puts "3 - Найвищий і найнижчий середній бал"
  puts "4 - Середній бал за предметами"
  puts "5 - Пошук студента за іменем"
  puts "6 - Додати оцінку"
  puts "7 - Редагувати оцінку"
  puts "8 - Видалити оцінку"
  puts "9 - Звіт у report.txt"
  puts "0 - Вихід"
end

# Головна програма

begin
  records = load_records(FILE_NAME)
rescue ArgumentError => e
  puts "Помилка у файлі students.csv: #{e.message}"
  puts "Програму зупинено."
  exit
end

running = true
while running
  show_menu

  begin
    choice = ask("Ваш вибір: ")

    if choice == "1"
      show_records(records)
    elsif choice == "2"
      show_student_averages(records)
    elsif choice == "3"
      show_best_and_worst(records)
    elsif choice == "4"
      show_subject_averages(records)
    elsif choice == "5"
      search_student(records)
    elsif choice == "6"
      add_grade(records)
    elsif choice == "7"
      edit_grade(records)
    elsif choice == "8"
      delete_grade(records)
    elsif choice == "9"
      make_report(records)
    elsif choice == "0"
      puts "До побачення!"
      running = false
    else
      puts "Помилка: оберіть число від 0 до 9."
    end
  rescue ArgumentError => e
    puts "Помилка: #{e.message}"
  end
end
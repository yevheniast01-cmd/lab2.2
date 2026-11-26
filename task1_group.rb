# Lab 2.2, variant 8, task 1
# Classes Student and Group
# Strings are written as %(text) - this is a normal string in Ruby

require %(date)

# Class Student - stores information about one student
class Student
  # getters
  attr_reader :id, :name, :surname, :fname, :birthday
  # setters
  attr_writer :name, :surname, :fname

  # Constructor
  def initialize(id, name, surname, fname, birthday)
    @id = id
    @name = name
    @surname = surname
    @fname = fname
    self.birthday = birthday
  end

  # Custom setter with date validation
  def birthday=(value)
    @birthday = value.is_a?(Date) ? value : Date.parse(value.to_s)
  rescue ArgumentError
    raise ArgumentError, %(Invalid birth date: #{value})
  end

  # Full name
  def full_name
    %(#{@surname} #{@name} #{@fname})
  end

  # Age calculation
  def age(on_date = Date.today)
    years = on_date.year - @birthday.year
    years -= 1 if on_date < Date.new(on_date.year, @birthday.month, @birthday.day)
    years
  end

  # Output information
  def to_s
    date = @birthday.strftime(%(%d.%m.%Y))
    %([#{@id}] #{full_name.ljust(30)} born #{date}, age #{age})
  end
end

# Class Group - container for students
class Group
  attr_reader :gid, :students
  attr_accessor :gname

  def initialize(gid, gname)
    @gid = gid
    @gname = gname
    @students = []
  end

  # Add - add a student
  def add(student)
    raise TypeError, %(Only Student objects can be added) unless student.is_a?(Student)
    raise ArgumentError, %(Student with id=#{student.id} already exists) if find_by_id(student.id)

    @students << student
    self
  end

  # Remove - remove a student by id
  def remove(id)
    student = find_by_id(id)
    @students.delete(student) if student
  end

  # Search - search by part of the full name
  def search(text)
    @students.select { |s| s.full_name.downcase.include?(text.downcase) }
  end

  # Find by id
  def find_by_id(id)
    @students.find { |s| s.id == id }
  end

  def size
    @students.size
  end

  # Average age
  def average_age
    return 0 if @students.empty?

    (@students.sum(&:age).to_f / @students.size).round(1)
  end

  # Output information about the group
  def print_info
    puts %(Group #{@gname}, gid=#{@gid}, students: #{size}, average age: #{average_age})
    @students.sort_by(&:surname).each { |s| puts %(  #{s}) }
  end
end

# -————— Demonstration -—————
group = Group.new(1, %(IST-23-1))

group.add(Student.new(1, %(Olena), %(Koval), %(Petrivna), %(2006-03-14)))
group.add(Student.new(2, %(Andrii), %(Bondar), %(Ivanovych), %(2006-11-02)))
group.add(Student.new(3, %(Mariia), %(Shevchuk), %(Olehivna), %(2006-07-21)))
group.add(Student.new(4, %(Taras), %(Kovalchuk), %(Vasylovych), %(2006-12-30)))

puts %(=== Initial group ===)
group.print_info

puts
puts %(=== Search by text: koval ===)
group.search(%(koval)).each { |s| puts %(  #{s}) }

puts
puts %(=== Change data with setters, id=3 ===)
s = group.find_by_id(3)
s.surname = %(Shevchuk-Melnyk)
s.birthday = %(2006-08-01)
puts %(  #{s})

puts
puts %(=== Remove student with id=2 ===)
removed = group.remove(2)
puts %(  Removed: #{removed.full_name})
group.print_info

puts
puts %(=== Error handling ===)
begin
  group.add(Student.new(1, %(Ivan), %(Dubl), %(Ivanovych), %(2006-01-01)))
rescue ArgumentError => e
  puts %(  Error: #{e.message})
end

begin
  Student.new(9, %(Petro), %(Test), %(Petrovych), %(2006-02-30))
rescue ArgumentError => e
  puts %(  Error: #{e.message})
end

puts %(  Remove non-existing id=99: #{group.remove(99).inspect})
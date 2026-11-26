# Lab 2.2, variant 8, task 3
# Class SquareMatrix3 - square matrix 3x3:
# sum of main diagonal elements (trace) and determinant

class SquareMatrix3
  SIZE = 3

  attr_reader :rows # getter for the whole matrix

  # Constructor: 3x3 array, zero matrix by default
  def initialize(rows = Array.new(SIZE) { Array.new(SIZE, 0) })
    self.rows = rows
  end

  # Setter with size and type check
  def rows=(new_rows)
    unless new_rows.is_a?(Array) && new_rows.size == SIZE &&
           new_rows.all? { |r| r.is_a?(Array) && r.size == SIZE && r.all?(Numeric) }
      raise ArgumentError, %(Matrix must be 3x3 and contain only numbers)
    end

    @rows = new_rows.map(&:dup) # copy
  end

  # Get one element: m[i, j], indexes 0..2
  def [](i, j)
    check_index(i, j)
    @rows[i][j]
  end

  # Set one element: m[i, j] = value
  def []=(i, j, value)
    check_index(i, j)
    raise ArgumentError, %(Element must be a number) unless value.is_a?(Numeric)

    @rows[i][j] = value
  end

  # Sum of main diagonal elements: a11 + a22 + a33
  def diagonal_sum
    (0...SIZE).sum { |i| @rows[i][i] }
  end

  # Determinant by the rule of Sarrus:
  # det = a11*a22*a33 + a12*a23*a31 + a13*a21*a32
  #     - a13*a22*a31 - a11*a23*a32 - a12*a21*a33
  def determinant
    a = @rows
    a[0][0] * a[1][1] * a[2][2] +
      a[0][1] * a[1][2] * a[2][0] +
      a[0][2] * a[1][0] * a[2][1] -
      a[0][2] * a[1][1] * a[2][0] -
      a[0][0] * a[1][2] * a[2][1] -
      a[0][1] * a[1][0] * a[2][2]
  end

  # Second way - expansion by the first row, for checking
  def determinant_by_expansion
    a = @rows
    a[0][0] * (a[1][1] * a[2][2] - a[1][2] * a[2][1]) -
      a[0][1] * (a[1][0] * a[2][2] - a[1][2] * a[2][0]) +
      a[0][2] * (a[1][0] * a[2][1] - a[1][1] * a[2][0])
  end

  # Singular matrix: determinant is 0
  def singular?
    determinant.zero?
  end

  # Output the matrix
  def to_s
    width = @rows.flatten.map { |x| x.to_s.length }.max
    lines = @rows.map do |r|
      %(| #{r.map { |x| x.to_s.rjust(width) }.join(%(  ))} |)
    end
    lines.join(%(\n))
  end

  # Class method - matrix with random integers
  def self.random(range = -9..9)
    new(Array.new(SIZE) { Array.new(SIZE) { rand(range) } })
  end

  private

  def check_index(i, j)
    return if i.between?(0, SIZE - 1) && j.between?(0, SIZE - 1)

    raise IndexError, %(Index #{i}, #{j} is out of matrix 3x3)
  end
end

# -————— Demonstration -—————
def report(title, m)
  puts %(=== #{title} ===)
  puts m
  puts %(Sum of main diagonal:          #{m.diagonal_sum})
  puts %(Determinant, Sarrus rule:      #{m.determinant})
  puts %(Determinant, row expansion:    #{m.determinant_by_expansion})
  puts %(Singular matrix? #{m.singular?})
  puts
end

m1 = SquareMatrix3.new([[2, -1, 3],
                        [4,  0, 5],
                        [1,  2, 6]])
report(%(Matrix A), m1)

m2 = SquareMatrix3.new([[1, 2, 3],
                        [4, 5, 6],
                        [7, 8, 9]])
report(%(Matrix B, singular), m2)

puts %(=== Change element with setter: B[2, 2] = 10 ===)
m2[2, 2] = 10
report(%(Matrix B after change), m2)

m3 = SquareMatrix3.new([[1.5, 0, 0], [0, 2, 0], [0, 0, 4]])
report(%(Diagonal matrix C, real numbers), m3)

srand(8) # fixed seed = variant number, result is repeatable
report(%(Random matrix D), SquareMatrix3.random)

puts %(=== Error handling ===)
begin
  SquareMatrix3.new([[1, 2], [3, 4]])
rescue ArgumentError => e
  puts %(Error: #{e.message})
end

begin
  m1[3, 0]
rescue IndexError => e
  puts %(Error: #{e.message})
end
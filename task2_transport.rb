# Lab 2.2, variant 8, task 2
# Class hierarchy: Vehicle -> Car, Vehicle -> Train -> ExpressTrain
# Method travel_time is overridden in ALL classes of the hierarchy

# Module (mixin) - adds a passport method
module Describable
  def passport
    %(#{self.class::TYPE_NAME}: #{self})
  end
end

# Base class - vehicle
class Vehicle
  include Describable
  include Comparable # compare vehicles by max speed

  TYPE_NAME = %(Vehicle)

  @@count = 0 # class variable - number of created vehicles

  attr_reader :model, :max_speed, :capacity
  attr_accessor :fuel_rate # fuel per 100 km

  def initialize(model, max_speed, capacity, fuel_rate)
    raise ArgumentError, %(Speed must be positive) unless max_speed.positive?

    @model = model
    @max_speed = max_speed # km/h
    @capacity = capacity   # passengers
    @fuel_rate = fuel_rate # litres or kWh per 100 km
    @@count += 1
  end

  # Class method
  def self.count
    @@count
  end

  # Average speed
  def average_speed
    max_speed * 0.6
  end

  # OVERRIDDEN METHOD 1: travel time in hours
  def travel_time(distance)
    (distance / average_speed).round(2)
  end

  # OVERRIDDEN METHOD 2: trip cost for one passenger, UAH
  def trip_cost(distance, fuel_price = 55.0)
    (distance / 100.0 * fuel_rate * fuel_price / capacity).round(2)
  end

  # OVERRIDDEN METHOD 3: movement
  def move
    %(#{model} is moving)
  end

  def <=>(other)
    max_speed <=> other.max_speed
  end

  def to_s
    %(#{model}, Vmax=#{max_speed} km/h, seats=#{capacity})
  end
end

# Car
class Car < Vehicle
  TYPE_NAME = %(Car)

  attr_reader :doors

  def initialize(model, max_speed, capacity, fuel_rate, doors: 4)
    super(model, max_speed, capacity, fuel_rate) # parent constructor
    @doors = doors
  end

  # Car average speed is 70% of Vmax, but not more than 90 km/h
  def average_speed
    [max_speed * 0.7, 90.0].min
  end

  # Overridden: + 15 min rest for every 200 km
  def travel_time(distance)
    (distance / average_speed + (distance / 200) * 0.25).round(2)
  end

  def move
    %(#{model} drives on the road)
  end

  def to_s
    %(#{super}, doors=#{doors})
  end
end

# Train
class Train < Vehicle
  TYPE_NAME = %(Train)

  attr_reader :wagons

  def initialize(model, max_speed, wagons, seats_per_wagon, fuel_rate)
    super(model, max_speed, wagons * seats_per_wagon, fuel_rate)
    @wagons = wagons
  end

  # Overridden: + 5 min for every stop, about every 40 km
  def travel_time(distance)
    stops = distance / 40
    (distance / average_speed + stops * 5 / 60.0).round(2)
  end

  # Overridden: cost + fixed rate 0.9 UAH per km
  def trip_cost(distance, fuel_price = 55.0)
    (super + distance * 0.9).round(2)
  end

  def move
    %(#{model} goes by rail, wagons: #{wagons})
  end

  def to_s
    %(#{super}, wagons=#{wagons})
  end
end

# Express train - child of Train
class ExpressTrain < Train
  TYPE_NAME = %(Express train)

  attr_reader :stops

  def initialize(model, max_speed, wagons, seats_per_wagon, fuel_rate, stops:)
    super(model, max_speed, wagons, seats_per_wagon, fuel_rate)
    @stops = stops # express stops only at these stations
  end

  # Express has higher average speed
  def average_speed
    max_speed * 0.75
  end

  # Overridden: only planned stops, 3 min each
  def travel_time(distance)
    (distance / average_speed + stops.size * 3 / 60.0).round(2)
  end

  # Overridden: +30% for speed
  def trip_cost(distance, fuel_price = 55.0)
    (super * 1.3).round(2)
  end

  def move
    %(#{model} rushes with few stops: #{stops.join(%( - ))})
  end
end

# -————— Demonstration -—————
fleet = [
  Vehicle.new(%(Universal vehicle), 100, 10, 20),
  Car.new(%(Skoda Octavia), 210, 5, 6.5),
  Train.new(%(Passenger 91), 120, 12, 54, 400),
  ExpressTrain.new(%(Intercity 743), 160, 9, 60, 520,
                   stops: %w[Kyiv Vinnytsia Khmelnytskyi Ternopil])
]

distance = 480 # km, about Kyiv - Ternopil

puts %(=== Passports, mixin Describable ===)
fleet.each { |v| puts v.passport }

puts
puts %(=== Polymorphism: move ===)
fleet.each { |v| puts v.move }

puts
puts %(=== Polymorphism: travel_time and trip_cost for #{distance} km ===)
fleet.each do |v|
  printf(%(%-18s time: %6.2f h   cost per passenger: %8.2f UAH\n),
         v.model, v.travel_time(distance), v.trip_cost(distance))
end

puts
puts %(=== Hierarchy and comparison ===)
express = fleet.last
puts %(Ancestors of ExpressTrain: #{ExpressTrain.ancestors.take(5).join(%( < ))})
puts %(express.is_a?(Train) = #{express.is_a?(Train)}, is_a?(Car) = #{express.is_a?(Car)})
puts %(Fastest: #{fleet.max.model})
puts %(Car faster than Train? #{fleet[1] > fleet[2]})
puts %(Vehicles created, class variable count: #{Vehicle.count})

puts
puts %(=== Change attribute with setter ===)
car = fleet[1]
car.fuel_rate = 5.2
puts %(New trip cost for #{car.model}: #{car.trip_cost(distance)} UAH)
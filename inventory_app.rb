# inventory_app.rb

# 1. The Book Class (The Blueprint)
class Book
  attr_accessor :title, :author, :isbn

  def initialize(title, author, isbn)
    @title = title
    @author = author
    @isbn = isbn
  end

  # A helper method to format the book data as a comma-separated string for our text file
  def to_file_format
    "#{@title},#{@author},#{@isbn}\n"
  end
end

# 2. The Inventory Class (The Logic & Database Manager)
class Inventory
  attr_accessor :books
  DB_FILE = 'books_db.txt'

  def initialize
    @books = []
    load_books # Load existing books from the file as soon as the app starts
  end

  def add_book(title, author, isbn)
    # Check if a book with this ISBN already exists (similar to Array.prototype.some in JS)
    if @books.any? { |b| b.isbn == isbn }
      puts "-> Error: A book with ISBN '#{isbn}' already exists!"
    else
      @books << Book.new(title, author, isbn)
      save_books # Update the text file
      puts "-> Success: '#{title}' added to inventory!"
    end
  end

  def remove_book(isbn)
    initial_count = @books.length
    
    # reject! modifies the array in place, removing items that match the condition (like Array.filter in JS)
    @books.reject! { |b| b.isbn == isbn }
    
    if @books.length < initial_count
      save_books # Update the text file since the array changed
      puts "-> Success: Book removed!"
    else
      puts "-> Error: No book found with ISBN '#{isbn}'."
    end
  end

  def list_books
    if @books.empty?
      puts "-> The inventory is currently empty."
    else
      puts "\n--- Current Inventory ---"
      # Iterate through the array and print each book's details
      @books.each do |book|
        puts "Title: #{book.title} | Author: #{book.author} | ISBN: #{book.isbn}"
      end
      puts "-------------------------"
    end
  end

  private # Methods below this line can only be called from inside the Inventory class

  def save_books
    # 'w' mode opens the file for writing and overwrites whatever is currently there (like fs.writeFileSync)
    File.open(DB_FILE, 'w') do |file|
      @books.each do |book|
        file.write(book.to_file_format)
      end
    end
  end

  def load_books
    # Only try to read if the file already exists
    if File.exist?(DB_FILE)
      File.readlines(DB_FILE).each do |line|
        # .chomp removes the \n newline character, .split turns the string into an array
        data = line.chomp.split(',')
        if data.length == 3
          @books << Book.new(data[0], data[1], data[2])
        end
      end
    end
  end
end

# 3. The Main Application Loop (The User Interface)
def run_app
  inventory = Inventory.new
  running = true

  while running
    puts "\n=== Library Inventory System ==="
    puts "1. List all books"
    puts "2. Add a new book"
    puts "3. Remove a book by ISBN"
    puts "4. Exit"
    print "Select an option (1-4): "
    
    choice = gets.chomp # gets user input from the terminal

    case choice
    when "1"
      inventory.list_books
      
    when "2"
      print "Enter Book Title: "
      title = gets.chomp
      print "Enter Book Author: "
      author = gets.chomp
      print "Enter Book ISBN: "
      isbn = gets.chomp
      
      # Basic validation to ensure no empty strings are saved
      if title.empty? || author.empty? || isbn.empty?
        puts "-> Error: All fields are required!"
      else
        inventory.add_book(title, author, isbn)
      end
      
    when "3"
      print "Enter the ISBN of the book to remove: "
      isbn = gets.chomp
      inventory.remove_book(isbn)
      
    when "4"
      puts "Goodbye!"
      running = false
      
    else
      puts "-> Invalid option. Please choose 1, 2, 3, or 4."
    end
  end
end

# Start the program
run_app
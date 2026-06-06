require 'time' # Required for formatting the timestamp correctly

# 1. Logger Module (Mixin)
module Logger
  def log_info(message)
    write_log("info", message)
  end

  def log_warning(message)
    write_log("warning", message)
  end

  def log_error(message)
    write_log("error", message)
  end

  private

  def write_log(type, message)
    # Formats time to match: 2024-05-11T01:00:13+03:00
    timestamp = Time.now.strftime("%Y-%m-%dT%H:%M:%S%:z")
    
    # 'a' mode appends to the file instead of overwriting it
    File.open("app.log", "a") do |file|
      file.puts("#{timestamp} -- #{type} -- #{message}")
    end
  end
end

# 2. User Class
class User
  attr_accessor :name, :balance

  def initialize(name, balance)
    @name = name
    @balance = balance
  end
end

# 3. Transaction Class
class Transaction
  # attr_reader ensures these values cannot be modified after initialization
  attr_reader :user, :value

  def initialize(user, value)
    @user = user
    @value = value
  end

  # Helper method to format the transaction description for logs and terminal
  def description
    "User #{user.name} transaction with value #{value}"
  end
end

# 4. Abstract Bank Class
class Bank
  def process_transactions(transactions, &block)
    # Ruby's way of enforcing abstract methods
    raise NotImplementedError, "You must implement the process_transactions method"
  end
end

# 5. CBABank Class
class CBABank < Bank
  include Logger # Pulls in the methods from the Logger module

  def initialize(bank_users)
    @bank_users = bank_users
  end

  def process_transactions(transactions, &block)
    # 5a. Log initial processing start
    transaction_descriptions = transactions.map { |t| t.description }.join(", ")
    log_info("Processing Transactions #{transaction_descriptions}...")

    # 5b. Process each transaction
    transactions.each do |transaction|
      begin
        # Check if user belongs to the bank
        unless @bank_users.include?(transaction.user)
          raise "#{transaction.user.name} not exist in the bank!!"
        end

        # Check for sufficient balance
        if transaction.user.balance + transaction.value < 0
          raise "Not enough balance"
        end

        # Apply the transaction
        transaction.user.balance += transaction.value
        log_info("#{transaction.description} succeeded")

        # Check for zero balance warning
        if transaction.user.balance == 0
          log_warning("#{transaction.user.name} has 0 balance")
        end

        # Execute callback block for success
        block.call(:success, transaction, nil)

      rescue StandardError => e
        # Handle failures and execute callback block for error
        log_error("#{transaction.description} failed with message #{e.message}")
        block.call(:failure, transaction, e.message)
      end
    end
  end
end


# ==========================================
# Main Execution (Testing the Application)
# ==========================================

# Setup Data
users = [
  User.new("Ali", 200),
  User.new("Peter", 500),
  User.new("Manda", 100)
]

out_side_bank_users = [
  User.new("Menna", 400),
]

transactions = [
  Transaction.new(users[0], -20),
  Transaction.new(users[0], -30),
  Transaction.new(users[0], -50),
  Transaction.new(users[0], -100),
  Transaction.new(users[0], -100),
  Transaction.new(out_side_bank_users[0], -100)
]

# Initialize Bank
cba_bank = CBABank.new(users)

# Process transactions and pass a block (callback) to handle the endpoint outputs
cba_bank.process_transactions(transactions) do |status, transaction, error_message|
  if status == :success
    puts "Call endpoint for success of #{transaction.description}"
  else
    puts "Call endpoint for failure of #{transaction.description} with reason #{error_message}"
  end
end
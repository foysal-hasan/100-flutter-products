const python = '''
# Names and values | 7
p: In Python a variable is a name attached to a value. Assignment with = does not copy the value. It points the name at it.
code: price = 12
code: total = price * 3
code: print(total)   # 36
p: Values have types. Text is str, whole numbers are int, decimals are float and yes-or-no values are bool. You never declare the type, but it matters.
key: "3" + "4" joins text into "34". 3 + 4 adds numbers and gives 7.
tip: Call type(x) whenever a result surprises you.
? What does "2" * 3 give? | "222" | 6 | An error | Multiplying a string repeats it.
# Lists and loops | 8
p: A list keeps values in order. Counting starts at zero, so the first item is at index 0 and the last at index -1.
code: cities = ["Lima", "Oslo", "Pune"]
code: for city in cities:
code:     print(city.upper())
p: The for loop takes one item at a time. The indented lines run once per item. Indentation is part of the language, not decoration.
key: Loop over the items themselves. You rarely need to count indexes by hand.
ex: total = sum(prices) replaces a loop that adds each price. Look for a built-in before writing a loop.
? What is cities[0] in the example? | "Lima" | "Oslo" | "Pune" | Indexes start at zero.
# Functions | 8
p: A function gives a name to a piece of work. It takes arguments and returns a result, so you can reuse and test it.
code: def with_tax(net, rate=0.2):
code:     return round(net * (1 + rate), 2)
code: with_tax(50)        # 60.0
code: with_tax(50, 0.1)   # 55.0
p: rate has a default value, so callers may leave it out. Variables created inside the function disappear when it ends.
key: return hands a value back. print only shows it on the screen.
tip: If you need "and" to describe a function, it is probably two functions.
? What does a function return without a return statement? | None | 0 | An error | None is Python's value for nothing.
# Dictionaries | 7
p: A dictionary looks up values by key instead of position. Use it when you would otherwise search a list.
code: stock = {"tea": 4, "coffee": 9}
code: stock["tea"] += 1
code: stock.get("cocoa", 0)   # 0
p: Asking for a missing key with square brackets raises a KeyError. get returns a fallback instead.
key: Keys are unique. Assigning to an existing key replaces its value.
ex: Counting words: counts[word] = counts.get(word, 0) + 1
? What does stock.get("milk", 0) return when milk is missing? | 0 | An error | "milk" | The second argument is the fallback.
! What is the type of 3 / 2 in Python 3? | float | int | str | The / operator always gives a float. Use // for whole numbers.
! What is the index of the last item in a list? | -1 | 1 | The same as the length | Negative indexes count from the end.
! What does a default argument do? | Makes the argument optional | Makes it constant | Checks its type | Callers may leave it out.
! What happens with stock["milk"] when the key is missing? | A KeyError is raised | It returns 0 | It adds the key | get is the forgiving alternative.
''';

const sql = '''
# Selecting columns and rows | 7
p: A table is a grid. SELECT chooses columns, FROM names the table and WHERE keeps only the rows that pass a test.
code: SELECT name, city
code: FROM customers
code: WHERE city = 'Porto'
code: ORDER BY name;
p: SQL describes the result you want. The database decides how to find it.
key: Without ORDER BY, the order of rows is not guaranteed.
tip: Text goes in single quotes. Double quotes are for names of columns and tables in standard SQL.
? Which clause filters rows? | WHERE | SELECT | FROM | SELECT picks columns, WHERE picks rows.
# Joining tables | 9
p: Data is split over tables so nothing is stored twice. Orders keep a customer_id instead of the customer's address.
code: SELECT o.id, c.name
code: FROM orders o
code: JOIN customers c
code:   ON c.id = o.customer_id;
p: An inner join returns only rows with a match on both sides. A LEFT JOIN keeps every row of the left table and fills the gaps with NULL.
key: To find customers without orders, use a LEFT JOIN and keep the rows where the order is NULL.
? Which join keeps customers who never ordered? | LEFT JOIN from customers | Inner JOIN | No join can | An inner join drops rows without a match.
# Grouping | 8
p: Aggregates such as COUNT, SUM and AVG turn many rows into one number. GROUP BY gives you one result per group.
code: SELECT city, COUNT(*) AS people
code: FROM customers
code: GROUP BY city
code: HAVING COUNT(*) > 10;
p: WHERE filters rows before they are grouped. HAVING filters the finished groups.
key: Every selected column is either grouped or aggregated.
? Where do you filter groups by their count? | HAVING | WHERE | ORDER BY | WHERE runs before the groups exist.
# Indexes | 6
p: Without an index, the database may read the whole table to find a few rows. An index is a sorted structure that leads straight to them, like the one in a book.
p: Indexes are not free. Each insert or update has to maintain them, and they take up space.
key: Index the columns you search, join and sort by often. Do not index everything.
tip: Most databases can explain their plan with a keyword such as EXPLAIN. Read it before you guess.
? What is the cost of adding an index? | Slower writes and more space | Slower reads | Lost data | Every change must update the index as well.
! What does SELECT * return? | All columns | All tables | The first row | The star stands for every column.
! What fills missing values in a LEFT JOIN? | NULL | 0 | An empty string | NULL marks an unknown value.
! Which function adds up a column? | SUM | COUNT | MAX | COUNT counts rows.
! In which order are these applied? | WHERE, GROUP BY, HAVING | HAVING, WHERE, GROUP BY | GROUP BY, HAVING, WHERE | Rows are filtered, grouped, then groups are filtered.
''';

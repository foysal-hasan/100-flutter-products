/// `title | skill | drill | summary | why`, then example lines
/// `problem | step | step | ... | answer`.
const trickContent = [
  '''
Add near tens|addition|nearTen|Adding 9, 19 or 28? Jump to the next ten and step back.|Round numbers are easier to add. The small correction at the end keeps the result exact.
46 + 19|19 is one less than 20|46 + 20 = 66|66 − 1 = 65|65
57 + 28|28 is two less than 30|57 + 30 = 87|87 − 2 = 85|85''',
  '''
Make a ten first|addition|makeTen|Move just enough from one number to fill the other up to ten.|Ten plus something needs no calculation at all, so splitting does the work for you.
8 + 7|8 needs 2 to become 10|Take 2 from the 7, 5 is left|10 + 5 = 15|15
9 + 6|9 needs 1 to become 10|Take 1 from the 6, 5 is left|10 + 5 = 15|15''',
  '''
Subtract by counting up|subtraction|countUp|When two numbers are close, walk from the smaller to the larger.|A difference is a distance. Counting up avoids borrowing.
63 − 58|From 58 to 60 is 2|From 60 to 63 is 3|2 + 3 = 5|5
104 − 87|From 87 to 90 is 3|From 90 to 104 is 14|3 + 14 = 17|17''',
  '''
Times 5: half of times 10|multiplication|timesFive|Halve the number, then multiply by ten.|5 is half of 10. For even numbers the half is whole, so only a zero is left to add.
18 × 5|Half of 18 is 9|9 × 10 = 90|90
46 × 5|Half of 46 is 23|23 × 10 = 230|230''',
  '''
Times 9: one less than times 10|multiplication|timesNine|Multiply by ten and take the number away once.|Nine groups are ten groups minus one group.
7 × 9|7 × 10 = 70|70 − 7 = 63|63
14 × 9|14 × 10 = 140|140 − 14 = 126|126''',
  '''
Times 11: add the digits|multiplication|timesEleven|Write the sum of the two digits between them.|11 is 10 + 1, so you add the number to itself shifted by one place.
34 × 11|3 + 4 = 7|Put the 7 between 3 and 4|374
58 × 11|5 + 8 = 13|Write the 3 in the middle: 5 3 8|Carry the 1: 5 becomes 6|638''',
  '''
Times 4: double, then double|multiplication|doubleDouble|Two easy doublings replace one multiplication.|4 is 2 × 2, and the order of multiplying does not matter.
17 × 4|17 doubled is 34|34 doubled is 68|68
36 × 4|36 doubled is 72|72 doubled is 144|144''',
  '''
Split into tens and ones|multiplication|splitTens|Multiply the tens, multiply the ones, add both.|You multiply each part separately and nothing is lost: 23 × 4 is 20 × 4 plus 3 × 4.
23 × 4|20 × 4 = 80|3 × 4 = 12|80 + 12 = 92|92
47 × 6|40 × 6 = 240|7 × 6 = 42|240 + 42 = 282|282''',
  '''
Square numbers that end in 5|squares|squareFive|Multiply the first digit by the next number and write 25 behind it.|(10n + 5)² equals 100 × n × (n + 1) + 25.
35²|The first digit is 3, the next number is 4|3 × 4 = 12|Write 25 behind it|1225
75²|7 × 8 = 56|Write 25 behind it|5625''',
  '''
Swap the percentage|percent|swapPercent|16% of 25 is the same as 25% of 16. Pick the easier one.|Both mean 16 × 25 ÷ 100, and multiplication works in any order.
16% of 25|Swap: 25% of 16|25% is a quarter|16 ÷ 4 = 4|4
48% of 50|Swap: 50% of 48|50% is a half|48 ÷ 2 = 24|24''',
];

//: # More Hashing Examples
//: Chapter: 03-Hashing
//:
//: Hash maps aren't only for "does it exist?" and "how many?". These examples use them to:
//: - group things by a shared key (Example 1, 4)
//: - remember the last place something was seen (Example 2)
//: - keep the best value seen so far for each key (Example 3)
import Foundation

/// Test helper: dictionary order isn't guaranteed, so sort the groups before comparing.
func normalized(_ groups: [[String]]) -> [[String]] {
    groups.map { $0.sorted() }.sorted { $0.lexicographicallyPrecedes($1) }
}

/*
 Example 1: 49. Group Anagrams

 Given an array of strings strs, group the anagrams together.

 For example, given strs = ["eat","tea","tan","ate","nat","bat"],
 return [["bat"],["nat","tan"],["ate","eat","tea"]].

 Notes:
 - Two strings are anagrams exactly when their sorted characters are equal,
   so the sorted string works as a key: "eat", "tea", "ate" -> "aet".
 - Map key -> list of the original strings, then return the map's values.
 - Time: O(n · m log m) for n strings of length up to m (sorting each one).
   Space: O(n · m) to store every string in the map.
 */
func groupAnagrams(_ strs: [String]) -> [[String]] {
    var stringGroup = [String: [String]]()
    
    for string in strs {
        let stringKey = String(string.sorted())
        stringGroup[stringKey, default: []].append(string)
    }
    return Array(stringGroup.values)
}

// Optimal solution using asciiValue
func groupAnagramsByCount(_ strs: [String]) -> [[String]] {
    var groups = [[Int]: [String]]()
    let aValue = Character("a").asciiValue!

    for word in strs {
        // Count each letter a–z. Anagrams end up with identical count arrays.
        var counts = Array(repeating: 0, count: 26)
        for character in word {
            counts[Int(character.asciiValue! - aValue)] += 1
        }
        
        groups[counts, default: []].append(word)
    }
    return Array(groups.values)
}

check(normalized(groupAnagrams(["eat", "tea", "tan", "ate", "nat", "bat"])),
      [["ate", "eat", "tea"], ["bat"], ["nat", "tan"]], "group anagrams: textbook example")
check(groupAnagrams([""]), [[""]], "group anagrams: empty string")
check(groupAnagrams(["a"]), [["a"]], "group anagrams: single word")

/*
 Example 2: 2260. Minimum Consecutive Cards to Pick Up

 Given an integer array cards, find the length of the shortest subarray that contains at least
 one duplicate. If there are no duplicates, return -1.

 For example, given cards = [1, 2, 6, 2, 1], return 3. We could pick up [2, 6, 2] which has a
 duplicate of 2. We could also pick up [1, 2, 6, 2, 1], but that is longer.

 Notes:
 - The shortest window ending at a repeated card always starts at the *previous* copy of that
   same card, so we only need each value's last index, not every index.
 - Map value -> last index seen. When we see the value again, the window is i - last + 1.
 - Time: O(n). Space: O(n).
 */
func minimumCardPickup(_ cards: [Int]) -> Int {
    var lastSeen = [Int: Int]()
    var answer = Int.max
    for (index, card) in cards.enumerated() {
        if let duplicateIndex = lastSeen[card] {
            answer = min(answer,(index - duplicateIndex) + 1)
        }
        lastSeen[card] = index
    }
    return answer == Int.max ? -1 : answer
}

check(minimumCardPickup([1, 2, 6, 2, 1]), 3, "card pickup: textbook example")
check(minimumCardPickup([3, 4, 2, 3, 4, 7]), 4, "card pickup: [3, 4, 2, 3]")
check(minimumCardPickup([1, 0, 5, 3]), -1, "card pickup: no duplicates")
check(minimumCardPickup([5, 5]), 2, "card pickup: adjacent pair")
check(minimumCardPickup([7, 1, 2, 3, 7, 7]), 2, "card pickup: 3 copies, nearest pair wins")

/*
 Example 3: 2342. Max Sum of a Pair With Equal Sum of Digits

 Given an array of integers nums, find the maximum value of nums[i] + nums[j], where nums[i]
 and nums[j] have the same digit sum (the sum of their individual digits). Return -1 if there
 is no pair of numbers with the same digit sum.

 For example, given nums = [18, 43, 36, 13, 7], return 54: 18 and 36 both have a digit sum of 9.

 Notes:
 - Group numbers by digit sum. For a group, the best pair is its two largest numbers.
 - Even better: keep only the largest number seen so far per digit sum. When a new number
   arrives with the same digit sum, pair it with that stored maximum, then update the maximum.
 - Time: O(n · d) where d is the number of digits (constant for bounded ints). Space: O(n).
 */
func digitSum(_ num: Int) -> Int {
    var number = num
    var digitSum = 0
    while number > 0 {
        digitSum += number % 10
        number = number / 10
    }
    return digitSum
}

check(digitSum(1234), 10, "digit sum helper")
check(digitSum(12345), 15, "digit sum helper 2")
check(digitSum(7), 7, "digit sum helper: single digit")

func maximumSum(_ nums: [Int]) -> Int {
    var largest = [Int: Int]()   // digit sum -> largest number seen with it
    var answer = -1
    for num in nums {
        let key = digitSum(num)
        if let best = largest[key] {
            answer = max(answer, best + num)   // pair with the best partner so far
        }
        largest[key] = max(largest[key] ?? num, num)
    }
    return answer
}

check(maximumSum([18, 43, 36, 13, 7]), 54, "equal digit sum: textbook example")
check(maximumSum([10, 12, 19, 14]), -1, "equal digit sum: no pair")
check(maximumSum([51, 71, 17, 42]), 93, "equal digit sum: two groups, best is 51 + 42")
check(maximumSum([9, 18, 36]), 54, "equal digit sum: 3 in one group, two largest win")

/*
 Example 4: 2352. Equal Row and Column Pairs

 Given an n x n matrix grid, return the number of pairs (R, C) where R is a row and C is a
 column, and R and C are equal if we consider them as 1D arrays.

 For example, given grid = [[3,2,1],[1,7,6],[2,7,7]], return 1: row 2 ([2, 7, 7]) equals
 column 1 ([2, 7, 7]).

 Notes:
 - Comparing every row with every column is O(n³).
 - Instead, count each row in a map (arrays are Hashable in Swift, so [Int] works as a key),
   do the same for columns, then for each row pattern add rowCount * columnCount.
 - Time: O(n²) to build both maps. Space: O(n²).
 */
func equalPairs(_ grid: [[Int]]) -> Int {
    
    var rowCounts = [[Int]: Int]()
    for row in grid {
        rowCounts[row, default: 0] += 1
    }
    
    var colCounts = [[Int]: Int]()
    for col in 0..<grid[0].count {
        let column = grid.map { $0[col] }
        colCounts[column, default: 0] += 1
    }
    
    var answer = 0
    for (pattern, rowCount) in rowCounts {
        answer += rowCount * colCounts[pattern, default: 0]
    }
    return answer
}

check(equalPairs([[3, 2, 1], [1, 7, 6], [2, 7, 7]]), 1, "equal pairs: textbook example")
check(equalPairs([[3, 1, 2, 2], [1, 4, 4, 5], [2, 4, 2, 2], [2, 4, 2, 2]]), 3, "equal pairs: duplicate rows count twice")
check(equalPairs([[1, 2], [3, 4]]), 0, "equal pairs: none")

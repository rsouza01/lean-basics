-- Lean as a calculator
#eval 2 + 3

-- Ask Lean for the type of something
#check 2 + 3
#check (2 : Int) - 5

-- Lean checking a proof
theorem two_add_three : 2 + 3 = 5 := by rfl

def square (n : Nat) : Nat := n * n

#eval square 7          -- 49

-- A function using a local variable
def kineticEnergy (m v : Nat) : Nat := (m * v * v) / 2

#eval kineticEnergy 4 3 -- 18

-- A recursive function
def factorial : Nat → Nat
  | 0     => 1
  | n + 1 => (n + 1) * factorial n

#eval factorial 5       -- 120

-- A theorem about a concrete value
theorem fact_five : factorial 5 = 120 := by rfl


-- 0 + n = n  (not true by definition, because Nat.add recurses on the second argument)
theorem zero_add' (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]

theorem my_comm (a b : Nat) : a + b = b + a := by omega

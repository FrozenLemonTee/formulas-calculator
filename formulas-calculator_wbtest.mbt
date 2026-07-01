///|
fn binding(name : String, value : String) -> InputBinding {
  InputBinding::new(name, value)
}

///|
test "list includes shipped formula names" {
  match run_list() {
    Ok(output) => {
      assert_true(output.contains("force"))
      assert_true(output.contains("ohm-voltage"))
      assert_true(output.contains("sensible-heat"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "show describes formula inputs" {
  match run_show("ohm-voltage") {
    Ok(output) => {
      assert_true(output.contains("name: ohm-voltage"))
      assert_true(output.contains("formula: V = I * R"))
      assert_true(output.contains("--current"))
      assert_true(output.contains("--resistance"))
    }
    Err(_) => assert_true(false)
  }
}

///|
test "calc force" {
  assert_eq(
    run_calc("force", [
      binding("mass", "2 kg"),
      binding("acceleration", "3 m/s^2"),
    ]),
    Ok("6 kg*m/s^2"),
  )
}

///|
test "calc kinetic energy" {
  assert_eq(
    run_calc("kinetic-energy", [
      binding("mass", "2 kg"),
      binding("velocity", "3 m/s"),
    ]),
    Ok("9 kg*m^2/s^2"),
  )
}

///|
test "calc ohm voltage" {
  assert_eq(
    run_calc("ohm-voltage", [
      binding("current", "2 A"),
      binding("resistance", "3 Ohm"),
    ]),
    Ok("6 kg*m^2/(s^3*A)"),
  )
}

///|
test "calc rejects missing input" {
  assert_eq(
    run_calc("force", [binding("mass", "2 kg")]),
    Err("missing input `acceleration`"),
  )
}

///|
test "calc rejects unknown formula" {
  assert_eq(run_calc("missing", []), Err("unknown formula `missing`"))
}

///|
test "calc rejects invalid quantity" {
  assert_eq(
    run_calc("force", [binding("mass", "2 kg"), binding("acceleration", "bad")]),
    Err("invalid quantity for `acceleration`: invalid number \"\""),
  )
}

///|
test "calc rejects input dimension mismatch" {
  match
    run_calc("ohm-voltage", [
      binding("current", "2 m"),
      binding("resistance", "3 Ohm"),
    ]) {
    Err(message) =>
      assert_true(message.contains("input `current` expects dimension"))
    Ok(_) => assert_true(false)
  }
}

///|
test "si output format" {
  assert_eq(
    run_calc(
      "force",
      [binding("mass", "2 kg"), binding("acceleration", "3 m/s^2")],
      format="si",
    ),
    Ok("6 kg·m/s²"),
  )
}

///|
test "calc normalizes compatible mass units" {
  assert_eq(
    run_calc("sensible-heat", [
      binding("mass", "2 g"),
      binding("specific_heat", "4186 J/(kg*K)"),
      binding("temperature_difference", "10 K"),
    ]),
    Ok("83.72 kg*m^2/s^2"),
  )
}

///|
test "calc normalizes compatible length units" {
  assert_eq(
    run_calc("work", [binding("force", "10 N"), binding("distance", "10 cm")]),
    Ok("1 kg*m^2/s^2"),
  )
}

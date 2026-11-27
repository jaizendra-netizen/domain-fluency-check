ExUnit.start()

defmodule FluencyTest do
  use ExUnit.Case

  @all_yes %{objection: :yes, shorthand: :yes, negotiable: :yes}

  test "a pause means vocabulary whatever else is true" do
    assert Fluency.verdict(true, @all_yes).status == :vocabulary
  end

  test "no pause and all three markers is fluent" do
    assert %{status: :fluent, held: 3} = Fluency.verdict(false, @all_yes)
  end

  test "no pause but missing markers is still building" do
    v = Fluency.verdict(false, %{@all_yes | negotiable: :no})
    assert v.status == :building
    assert v.held == 2
  end

  test "wrong shorthand does not count and is reported" do
    v = Fluency.verdict(false, %{@all_yes | shorthand: :wrong})
    assert v.held == 2
    assert v.wrong == [:shorthand]
  end

  test "constraint versus preference" do
    assert {:constraint, _} = Fluency.constraint("regulatory")
    assert {:constraint, _} = Fluency.constraint("technical")
    assert {:constraint, _} = Fluency.constraint("metric")
    assert Fluency.constraint("preference") == :preference
    assert Fluency.constraint("vibes") == :unknown
  end

  test "reps count down and stop at zero" do
    [{_, t, _}, {_, c, _}, {_, k, _}] = Fluency.reps(12, 3, 1)
    assert {t, c, k} == {8, 2, 1}
    [{_, t2, _}, {_, c2, _}, {_, k2, _}] = Fluency.reps(30, 9, 3)
    assert {t2, c2, k2} == {0, 0, 0}
  end

  test "tally uses the 0 to 3 scale and rejects others" do
    assert Fluency.tally([3, 2, 1, 0, 1, 1]) == %{3 => 1, 2 => 1, 1 => 3, 0 => 1}
    assert_raise ArgumentError, fn -> Fluency.tally([4]) end
  end

  test "the three markers are the three the guide lists" do
    assert Enum.map(Fluency.markers(), &elem(&1, 0)) == [:objection, :shorthand, :negotiable]
  end
end

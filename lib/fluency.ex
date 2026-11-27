defmodule Fluency do
  @moduledoc """
  Self-assessment helpers for domain fluency: vocabulary versus fluency, the
  three markers heard in a live room, the three reps, constraint kinds and the
  0-3 skill scale. The code counts; a person answers.
  """

  @markers [
    {:objection, "You hear the next objection before it arrives"},
    {:shorthand, "You use their internal shorthand back to them, correctly"},
    {:negotiable, "You know which stated requirement is actually negotiable"}
  ]

  @constraint_kinds %{
    "regulatory" => "A regulatory or contractual obligation the buyer cannot waive",
    "technical" => "A technical reality of their environment that rules out whole categories of solution",
    "metric" => "An internal metric the buyer is measured on, which any new tool has to move in the right direction"
  }

  @scale %{3 => "critical", 2 => "important", 1 => "useful", 0 => "not the job"}

  def markers, do: @markers
  def constraint_kinds, do: @constraint_kinds
  def scale, do: @scale

  @doc """
  The pause test: say your buyer's phrase for what you sell, out loud, on a live
  call, without translating it first. `paused` true means you have vocabulary.
  Markers is a map of marker => :yes | :no | :wrong.
  """
  def verdict(paused, markers) when is_boolean(paused) and is_map(markers) do
    held = Enum.count(@markers, fn {k, _} -> Map.get(markers, k) == :yes end)
    wrong = Enum.filter(@markers, fn {k, _} -> Map.get(markers, k) == :wrong end) |> Enum.map(&elem(&1, 0))

    status =
      cond do
        paused -> :vocabulary
        held == 3 -> :fluent
        true -> :building
      end

    %{status: status, held: held, wrong: wrong}
  end

  def describe(%{status: :vocabulary}),
    do: "Vocabulary: you paused to translate. Vocabulary is the entry fee, not the advantage."

  def describe(%{status: :fluent}),
    do: "Fluent on this evidence: no pause and all three markers present."

  def describe(%{status: :building, held: h}),
    do: "No pause, #{h} of 3 markers present. Keep taking reps in live conversations."

  @doc "A constraint decides whether a deal is possible at all; a preference does not."
  def constraint(kind) do
    case Map.fetch(@constraint_kinds, kind) do
      {:ok, text} -> {:constraint, text}
      :error -> if kind == "preference", do: :preference, else: :unknown
    end
  end

  @doc "Progress on the three reps: tickets read, calls listened to, constraints learned."
  def reps(tickets, calls, constraints) do
    [
      {"Read the last twenty support tickets", max(20 - tickets, 0), "tickets to go"},
      {"Sit in on calls silently before you run them", max(5 - calls, 0), "calls to go"},
      {"Learn the two or three constraints that shape every deal", max(2 - constraints, 0), "constraint(s) to go"}
    ]
  end

  @doc "Tally role scores on the 0-3 scale into the four labels."
  def tally(scores) when is_list(scores) do
    Enum.reduce(scores, %{3 => 0, 2 => 0, 1 => 0, 0 => 0}, fn s, acc ->
      if Map.has_key?(@scale, s) do
        Map.update!(acc, s, &(&1 + 1))
      else
        raise ArgumentError, "score must be 0-3, got #{inspect(s)}"
      end
    end)
  end
end

defmodule Fluency.CLI do
  def main(args) do
    case args do
      ["check" | rest] -> check(rest)
      ["constraint", kind] -> constraint(kind)
      ["reps" | rest] -> reps(rest)
      ["matrix" | scores] when scores != [] -> matrix(scores)
      _ -> usage()
    end
  end

  defp usage do
    IO.puts("""
    fluency: is it vocabulary or fluency?

      check --paused yes|no --objection yes|no|wrong --shorthand yes|no|wrong --negotiable yes|no|wrong
      constraint regulatory|technical|metric|preference
      reps --tickets N --calls N --constraints N
      matrix SCORE...        (each 0 to 3: 3 critical, 2 important, 1 useful, 0 not the job)
    """)
  end

  defp opts(rest) do
    rest
    |> Enum.chunk_every(2)
    |> Enum.reduce(%{}, fn
      ["--" <> k, v], acc -> Map.put(acc, k, v)
      _, _ -> halt("bad arguments")
    end)
  end

  defp halt(msg) do
    IO.puts(:stderr, "error: " <> msg)
    System.halt(2)
  end

  defp answer(o, key) do
    case Map.get(o, key) do
      "yes" -> :yes
      "no" -> :no
      "wrong" -> :wrong
      nil -> halt("missing --#{key}")
      other -> halt("--#{key} must be yes, no or wrong, got #{other}")
    end
  end

  defp check(rest) do
    o = opts(rest)

    paused =
      case Map.get(o, "paused") do
        "yes" -> true
        "no" -> false
        _ -> halt("--paused must be yes or no")
      end

    markers = %{
      objection: answer(o, "objection"),
      shorthand: answer(o, "shorthand"),
      negotiable: answer(o, "negotiable")
    }

    v = Fluency.verdict(paused, markers)
    IO.puts(Fluency.describe(v))

    if v.wrong != [] do
      IO.puts("Used wrongly: #{Enum.join(v.wrong, ", ")}. Using shorthand slightly wrong is worse than not using it.")
    end
  end

  defp constraint(kind) do
    case Fluency.constraint(kind) do
      {:constraint, text} -> IO.puts("Constraint: #{text}.")
      :preference -> IO.puts("Not a constraint. A preference does not decide whether a deal is possible at all.")
      :unknown -> halt("kind must be regulatory, technical, metric or preference")
    end
  end

  defp reps(rest) do
    o = opts(rest)
    n = fn k -> case Integer.parse(Map.get(o, k, "0")) do {i, ""} when i >= 0 -> i; _ -> halt("--#{k} must be a whole number") end end

    for {name, left, unit} <- Fluency.reps(n.("tickets"), n.("calls"), n.("constraints")) do
      IO.puts("#{name}: #{left} #{unit}")
    end
  end

  defp matrix(scores) do
    ints =
      Enum.map(scores, fn s ->
        case Integer.parse(s) do {i, ""} when i in 0..3 -> i; _ -> halt("scores must be 0 to 3, got #{s}") end
      end)

    t = Fluency.tally(ints)
    scale = Fluency.scale()

    for k <- [3, 2, 1, 0] do
      IO.puts("#{Map.fetch!(scale, k)}: #{Map.fetch!(t, k)}")
    end
  end
end

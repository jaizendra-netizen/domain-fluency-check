defmodule DomainFluencyCheck.MixProject do
  use Mix.Project

  def project do
    [
      app: :domain_fluency_check,
      version: "1.0.0",
      elixir: "~> 1.14",
      start_permanent: false,
      deps: [{:ex_doc, "~> 0.34", only: :dev, runtime: false}],
      docs: [main: "readme", extras: ["README.md"], source_url: "https://github.com/jaizendra-netizen/domain-fluency-check", homepage_url: "https://www.onegtmlab.dev/blog/domain-fluency-why-learning-the-space-is-not-the-same-as-being-fluent-in-it"],
      description: "Elixir command-line self-assessment that turns the domain-fluency pause test, three markers and three reps into commands. You answer, the code only counts.",
      package: [
        licenses: ["MIT"],
        files: ~w(lib bin test mix.exs README.md LICENSE),
        links: %{
          "GitHub" => "https://github.com/jaizendra-netizen/domain-fluency-check",
          "Website" => "https://www.onegtmlab.dev/blog/domain-fluency-why-learning-the-space-is-not-the-same-as-being-fluent-in-it"
        }
      ]
    ]
  end

  def application, do: [extra_applications: [:logger]]
end

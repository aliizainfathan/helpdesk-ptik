# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     HelpdeskPtik.Repo.insert!(%HelpdeskPtik.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.
alias HelpdeskPtik.Repo
alias HelpdeskPtik.Helpdesk.Category

categories = [
  "Network & Jaringan",
  "Hardware & Komputer",
  "Software & Aplikasi",
  "Akun & Akses",
  "Lainnya"
]

Enum.each(categories, fn name ->
  Repo.insert!(%Category{name: name})
end)

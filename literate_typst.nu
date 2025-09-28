# Allows for literate programming using typst files.
#
# You should provide a metadata field at the top header level with the output filename like so:
#
#     = Title
#     #metadata("main.c")
#
# Note that typst query is still imperfect and doesn't let you query for raw blocks as they are not
# locatable. This means you can't have a long typst file with each heading mapping to a different
# file, though that's probably a corner use case because for long documents you should be splitting
# the typst source into several files anyway.
#
# Saving is --forced, meaning it will overwrite. Appending could be interesting for writing code from
# several typst files to the same source file, but it is what it is.
export def main [
  file: string # typst file to extract code blocks from
  tag: string = "<code>" # tag to look for. Will be wrapped in '<>' automatically if not already.
] {
  let _dest = typst query $file "metadata.where().after(heading.where(level:1))" --field value | from json
  # ensure the tag is enclosed in a <> pair
  let tag = '<' ++ ($tag | str trim --left --char '<' | str trim --right --char '>') ++ '>'
  # extract the code blocks
  let blocks = typst query $file $tag | from json

  $blocks
  | get text
  | str join (char newline)
  | do {
    let input = $in
    match ($blocks | get lang.0) {
      "python" => ($input | ruff format -)
      _ => $input
    }
  }
  | save -f $_dest.0
}

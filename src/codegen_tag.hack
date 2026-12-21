/** sgml-stream-codegen is MIT licensed, see /LICENSE. */
namespace HTL\SGMLStreamCodegen;

use namespace HH\Lib\{C, Str};
use function var_export;

function codegen_tag(
  CodegenFile $file,
  TagDefinition $def,
  string $tag_name,
  ?string $namespace = null,
)[defaults]: void {
  // A leading colon makes the XHP class name absolute, even in a namespace.
  $declaration = 'xhp class '.$tag_name;
  if ($tag_name === 'object') {
    $prefix = $namespace is null ? '' : Str\replace($namespace, '\\', ':').':';
    $declaration = 'class :'.$prefix.$tag_name;
  }

  $file->append(
    Str\format(
      "/**\n * @see %s\n%s */\nfinal %s extends %s",
      escape_doc_block_text($def['see']),
      wrap_doc_block(Shapes::idx($def, 'help')),
      $declaration,
      $def['base_class'],
    ),
  );

  if (!C\is_empty($def['interfaces'])) {
    $file->append(' implements '.Str\join($def['interfaces'], ', '));
  }

  $file->append('{');
  $file->newline();

  foreach ($def['traits'] as $trait) {
    $file->append(Str\format('use %s;', $trait));
  }

  $file->newline();

  $file->append(
    Str\format(
      'const string TAG_NAME = %s;',
      var_export($tag_name, true) as string,
    ),
  );

  $file->append(codegen_attributes($def['attributes']));

  $file->append('}');
}

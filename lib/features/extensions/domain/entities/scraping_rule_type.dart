/// Tipos de reglas de extracción soportadas por el motor de scraping aislado
enum ScrapingRuleType {
  regex,
  jsonLd,
  htmlCss,
  selector,
  attribute;

  String get label {
    switch (this) {
      case ScrapingRuleType.regex:
        return 'Expresión Regular';
      case ScrapingRuleType.jsonLd:
        return 'JSON-LD Schema';
      case ScrapingRuleType.htmlCss:
        return 'HTML / Selector CSS';
      case ScrapingRuleType.selector:
        return 'Selector de Elemento';
      case ScrapingRuleType.attribute:
        return 'Atributo HTML';
    }
  }
}

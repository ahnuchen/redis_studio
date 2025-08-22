enum FormatterType {
  script,
  external,
  template,
}

class CustomFormatter {
  final String id;
  final String name;
  final FormatterType type;
  final String description;
  final String? script;
  final String? externalCommand;
  final String? template;
  final List<String> parameters;
  final bool isBuiltIn;

  CustomFormatter({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    this.script,
    this.externalCommand,
    this.template,
    this.parameters = const [],
    this.isBuiltIn = false,
  });

  factory CustomFormatter.fromJson(Map<String, dynamic> json) {
    return CustomFormatter(
      id: json['id'],
      name: json['name'],
      type: FormatterType.values[json['type']],
      description: json['description'],
      script: json['script'],
      externalCommand: json['externalCommand'],
      template: json['template'],
      parameters: List<String>.from(json['parameters'] ?? []),
      isBuiltIn: json['isBuiltIn'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.index,
      'description': description,
      'script': script,
      'externalCommand': externalCommand,
      'template': template,
      'parameters': parameters,
      'isBuiltIn': isBuiltIn,
    };
  }

  CustomFormatter copyWith({
    String? id,
    String? name,
    FormatterType? type,
    String? description,
    String? script,
    String? externalCommand,
    String? template,
    List<String>? parameters,
    bool? isBuiltIn,
  }) {
    return CustomFormatter(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      description: description ?? this.description,
      script: script ?? this.script,
      externalCommand: externalCommand ?? this.externalCommand,
      template: template ?? this.template,
      parameters: parameters ?? this.parameters,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }

  bool get isScriptType => type == FormatterType.script;
  bool get isExternalType => type == FormatterType.external;
  bool get isTemplateType => type == FormatterType.template;
}
/// 时间的三个去向：先留给自己，再给工作，剩下的归入其他。
enum TimeCategory { self, work, other }

extension TimeCategoryX on TimeCategory {
  String get label {
    switch (this) {
      case TimeCategory.self:
        return '自己';
      case TimeCategory.work:
        return '工作';
      case TimeCategory.other:
        return '其他';
    }
  }

  String get hint {
    switch (this) {
      case TimeCategory.self:
        return '成长 · 健康 · 热爱';
      case TimeCategory.work:
        return '职责 · 事业 · 交付';
      case TimeCategory.other:
        return '生活 · 他人 · 杂事';
    }
  }

  String get storageKey => name;
}

TimeCategory timeCategoryFromName(Object? value) {
  for (final category in TimeCategory.values) {
    if (category.name == value) return category;
  }
  return TimeCategory.other;
}

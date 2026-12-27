import 'package:flutter/material.dart';

const cities = <String, String>{
  'Алматы': 'Алматы',
  'Астана': 'Астана',
  'Шымкент': 'Шымкент',
  'Кокшетау': 'Көкшетау',
  'Косшы': 'Қосшы',
  'Степногорск': 'Степногорск',
  'Акколь': 'Ақкөл',
  'Атбасар': 'Атбасар',
  'Державинск': 'Державинск',
  'Ерейментау': 'Ерейментау',
  'Есиль': 'Есіл',
  'Макинск': 'Макинск',
  'Степняк': 'Степняк',
  'Щучинск': 'Щучинск',
  'Актобе': 'Ақтөбе',
  'Алга': 'Алға',
  'Кандыагаш': 'Қандыағаш',
  'Хромтау': 'Хромтау',
  'Шалкар': 'Шалқар',
  'Эмба': 'Ембі',
  'Жем': 'Жем',
  'Темир': 'Темір',
  'Алатау': 'Алатау',
  'Конаев': 'Қонаев',
  'Есик': 'Есік',
  'Каскелен': 'Қаскелең',
  'Талгар': 'Талғар',
  'Атырау': 'Атырау',
  'Кульсары': 'Құлсары',
  'Усть-Каменогорск': 'Өскемен',
  'Риддер': 'Риддер',
  'Алтай': 'Алтай',
  'Зайсан': 'Зайсан',
  'Серебрянск': 'Серебрянск',
  'Шемонаиха': 'Шемонаиха',
  'Тараз': 'Тараз',
  'Каратау': 'Қаратау',
  'Жанатас': 'Жаңатас',
  'Шу': 'Шу',
  'Уральск': 'Орал',
  'Аксай': 'Ақсай',
  'Караганда': 'Қарағанды',
  'Абай': 'Абай',
  'Балхаш': 'Балқаш',
  'Каркаралинск': 'Қарқаралы',
  'Приозерск': 'Приозерск',
  'Саран': 'Саран',
  'Темиртау': 'Теміртау',
  'Шахтинск': 'Шахтинск',
  'Костанай': 'Қостанай',
  'Аркалык': 'Арқалық',
  'Житикара': 'Жітіқара',
  'Лисаковск': 'Лисаковск',
  'Рудный': 'Рудный',
  'Тобыл': 'Тобыл',
  'Кызылорда': 'Қызылорда',
  'Аральск': 'Арал',
  'Байконур': 'Байқоңыр',
  'Казалинск': 'Қазалы',
  'Актау': 'Ақтау',
  'Жанаозен': 'Жаңаөзен',
  'Форт-Шевченко': 'Форт-Шевченко',
  'Семей': 'Семей',
  'Аягоз': 'Аягөз',
  'Курчатов': 'Курчатов',
  'Шар': 'Шар',
  'Талдыкорган': 'Талдықорған',
  'Текели': 'Текели',
  'Жаркент': 'Жаркент',
  'Сарканд': 'Сарқан',
  'Ушарал': 'Үшарал',
  'Уштобе': 'Үштөбе',
  'Жезказган': 'Жезқазған',
  'Сатпаев': 'Сәтбаев',
  'Каражал': 'Қаражал',
  'Павлодар': 'Павлодар',
  'Аксу': 'Ақсу',
  'Экибастуз': 'Екібастұз',
  'Петропавловск': 'Петропавл',
  'Булаево': 'Булаев',
  'Мамлютка': 'Мамлют',
  'Сергеевка': 'Сергеев',
  'Тайынша': 'Тайынша',
  'Туркестан': 'Түркістан',
  'Арыс': 'Арыс',
  'Кентау': 'Кентау',
  'Жетысай': 'Жетісай',
  'Ленгер': 'Леңгір',
  'Сарыагаш': 'Сарыағаш',
  'Шардара': 'Шардара',
};

String _normalized(String text) {
  const native = 'әғқңөұүһіё';
  const plain = 'агкноуухие';
  var value = text.toLowerCase().replaceAll(RegExp(r'[\s-]'), '');
  for (var i = 0; i < native.length; i++) {
    value = value.replaceAll(native[i], plain[i]);
  }
  return value;
}

Future<String?> pickCity(
  BuildContext context, {
  required bool kk,
  required String current,
}) {
  final list = cities.entries.toList();
  String label(MapEntry<String, String> e) => kk ? e.value : e.key;
  list.sort((a, b) => _normalized(label(a)).compareTo(_normalized(label(b))));
  var query = '';
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (sheet) => StatefulBuilder(
      builder: (ctx, update) {
        final results = list
            .where(
              (e) =>
                  _normalized(e.key).contains(query) ||
                  _normalized(e.value).contains(query),
            )
            .toList();
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: MediaQuery.sizeOf(ctx).height * .72,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 10, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            kk ? 'Қаланы таңдаңыз' : 'Выберите город',
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheet),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: TextField(
                      onChanged: (value) =>
                          update(() => query = _normalized(value)),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: kk ? 'Қаланы іздеу' : 'Поиск города',
                        filled: true,
                        fillColor: const Color(0xfff0f6f4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: results.isEmpty
                        ? Center(
                            child: Text(
                              kk ? 'Қала табылмады' : 'Город не найден',
                            ),
                          )
                        : ListView.builder(
                            key: ValueKey(query),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            itemCount: results.length,
                            itemBuilder: (_, i) {
                              final e = results[i];
                              final selected = current == label(e);
                              return ListTile(
                                title: Text(label(e)),
                                selected: selected,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                selectedTileColor: const Color(0xffe6f6ed),
                                trailing: selected
                                    ? const Icon(Icons.check_rounded)
                                    : null,
                                onTap: () => Navigator.pop(sheet, label(e)),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

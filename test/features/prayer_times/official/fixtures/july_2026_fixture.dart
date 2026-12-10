const kJuly2026SampleRow = '''
<tr class="today">
  <td>Сешанбе</td>
  <td>14.07.2026</td>
  <td>29.01.1447</td>
  <td>03:36 - 05:08</td>
  <td>12:40 - 17:58</td>
  <td>17:59 - 19:37</td>
  <td>19:38 - 19:59</td>
  <td>20:00 - 20:40</td>
  <td>21:30 - 03:35</td>
</tr>
''';

String july2026FullMonthHtml() {
  final buffer = StringBuffer();
  for (var day = 1; day <= 31; day++) {
    final dd = day.toString().padLeft(2, '0');
    buffer.writeln('''
<tr>
  <td>Душанбе</td>
  <td>$dd.07.2026</td>
  <td>01.01.1447</td>
  <td>03:30 - 05:00</td>
  <td>12:40 - 17:50</td>
  <td>17:51 - 19:30</td>
  <td>19:31 - 19:50</td>
  <td>19:51 - 20:30</td>
  <td>21:20 - 03:25</td>
</tr>
''');
  }
  return buffer.toString();
}

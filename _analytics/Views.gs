// Bind to a dedicated private Google Sheet. Run setup once as the owner.
function setup() {
  const book = SpreadsheetApp.getActiveSpreadsheet();
  const sheet = book.getSheetByName('Views') || book.insertSheet('Views');
  sheet.getRange('A1:B1').setValues([['Total page views', '=SUM(B3:B)+D1']]);
  sheet.getRange('A2:B2').setValues([['Note or article', 'Views']]);
  sheet.hideColumns(4);
  sheet.setFrozenRows(2);
  sheet.setColumnWidth(1, 390);
  PropertiesService.getScriptProperties().setProperty('sheet', book.getId());
}

function doPost(e) {
  const key = e.postData.contents;
  if (key !== 'other' && !/^(notes|blog\/posts)\/[\p{L}\p{N}_./ -]{1,300}\.html$/u.test(key))
    return ContentService.createTextOutput('');
  const lock = LockService.getScriptLock();
  lock.waitLock(10000);
  try {
    const sheet = SpreadsheetApp.openById(
      PropertiesService.getScriptProperties().getProperty('sheet')
    ).getSheetByName('Views');
    if (key === 'other') {
      // Keep non-article views in a hidden column, out of the ranking.
      const cell = sheet.getRange('D1');
      cell.setValue(Number(cell.getValue()) + 1);
    } else {
      const row = sheet.getRange('A3:A').createTextFinder(key)
        .matchEntireCell(true).matchCase(true).findNext();
      if (row) {
        const count = row.offset(0, 1);
        count.setValue(Number(count.getValue()) + 1);
      } else {
        sheet.appendRow([key, 1]);
      }
      sheet.getRange(3, 1, sheet.getLastRow() - 2, 2).sort({column: 2, ascending: false});
    }
    SpreadsheetApp.flush();
  } finally {
    lock.releaseLock();
  }
  return ContentService.createTextOutput('');
}

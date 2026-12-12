const chalk = require("chalk");

function label(book) {
  if (!Number.isInteger(book.id) || book.id <= 0 || !book.title?.trim()) {
    throw new TypeError("invalid book");
  }
  return chalk.blue(book.title.trim()) + " [" + book.id + "]";
}
module.exports = {label};
if (require.main === module) console.log(label({title:"Blue Sea, revised", id:17}));

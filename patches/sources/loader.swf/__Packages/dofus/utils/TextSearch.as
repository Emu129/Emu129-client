// Comparaison de textes sans tenir compte des accents ni des majuscules, pour les champs de recherche.
class dofus.utils.TextSearch
{
   static var ACCENTED = "ÀÁÂÃÄÈÉÊËÌÍÎÏÒÓÔÕÖÙÚÛÜÝŸÇÑ";
   static var PLAIN = "AAAAAEEEEIIIIOOOOOUUUUYYCN";
   static function normalize(sText)
   {
      var sUpper = sText.toUpperCase();
      var sResult = "";
      var i = 0;
      while(i < sUpper.length)
      {
         var sChar = sUpper.charAt(i);
         var nIndex = sChar.charCodeAt(0) < 128 ? -1 : ACCENTED.indexOf(sChar);
         sResult += nIndex == -1 ? sChar : PLAIN.charAt(nIndex);
         i = i + 1;
      }
      return sResult;
   }
}

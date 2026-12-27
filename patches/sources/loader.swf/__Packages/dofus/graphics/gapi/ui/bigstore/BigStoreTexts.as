// Textes communs aux deux fenêtres d'un hôtel de vente (EMU129-142)
class dofus.graphics.gapi.ui.bigstore.BigStoreTexts
{
   // Réponses du serveur à la place d'un prix moyen
   static var NEVER_SOLD = -1;
   static var NOT_COMPUTED = -2;
   static function formatKamas(oApi, nKamas)
   {
      return new ank.utils.ExtendedString(nKamas).addMiddleChar(oApi.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   static function getMiddlePrice(oApi, nPrice)
   {
      switch(nPrice)
      {
         case NEVER_SOLD:
            return oApi.lang.getText("BIG_STORE_NOT_SOLD_YET");
         case NOT_COMPUTED:
            return oApi.lang.getText("BIG_STORE_UNCALCULABLE");
         default:
            return oApi.lang.getText("MIDDLEPRICE",[formatKamas(oApi,nPrice)]);
      }
   }
   // Règles de l'hôtel, au survol de son bouton d'information. Le Retro y rappelle aussi ses emplacements gagnés tous
   // les dix niveaux : une règle de son serveur, le nôtre en donne un nombre fixe.
   static function getRules(oApi, oData)
   {
      var sText = oApi.lang.getText("BIGSTORE_MAX_LEVEL") + " : " + oData.maxLevel;
      sText += "\n" + oApi.lang.getText("BIGSTORE_TAX") + " : " + oData.tax + "%";
      sText += "\n" + oApi.lang.getText("BIGSTORE_MAX_ITEM_PER_ACCOUNT") + " : " + oData.maxItemCount;
      sText += "\n" + oApi.lang.getText("BIGSTORE_MAX_SELL_TIME") + " : " + oData.maxSellTime + " " + ank.utils.PatternDecoder.combine(oApi.lang.getText("HOURS"),"m",oData.maxSellTime < 2);
      sText += "\n\n" + oApi.lang.getText("BIGSTORE_TYPES") + " :";
      var aNames = [];
      var i = 0;
      while(i < oData.types.length)
      {
         aNames.push(oApi.lang.getItemTypeText(Number(oData.types[i])).n);
         i = i + 1;
      }
      aNames.sort();
      return sText + "\n - " + aNames.join("\n - ");
   }
}

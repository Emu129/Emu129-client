// La monnaie d'un prix ou d'une bourse : le symbole des kamas, ou à sa place l'icône du jeton que demande un marchand
// (Dofus Retro, EMU129-385).
class dofus.graphics.gapi.controls.inventory.MoneySymbol
{
   static var SIZE = 16;
   static var DEPTH = 9500;
   // Les ogrines du compte (EMU129-364)
   static var OGRINES = 0;
   // nToken : l'objet qui sert de monnaie, OGRINES, ou undefined pour des kamas
   static function show(mcOwner, mcKamaSymbol, nToken, bVisible)
   {
      mcKamaSymbol._visible = bVisible && nToken == undefined;
      if(mcOwner._ldrToken == undefined)
      {
         if(nToken == undefined)
         {
            return undefined;
         }
         mcOwner.attachMovie("Loader","_ldrToken",DEPTH,{scaleContent:true});
         mcOwner._ldrToken.setSize(SIZE,SIZE);
      }
      var oBounds = mcKamaSymbol.getBounds(mcOwner);
      mcOwner._ldrToken.move((oBounds.xMin + oBounds.xMax - SIZE) / 2,(oBounds.yMin + oBounds.yMax - SIZE) / 2);
      mcOwner._ldrToken._visible = bVisible && nToken != undefined;
      mcOwner._ldrToken.contentPath = getIcon(nToken);
   }
   static function getIcon(nToken)
   {
      if(nToken == undefined)
      {
         return "";
      }
      return nToken == OGRINES ? dofus.Constants.CLIPS_PATH + "ogrine.swf" : new dofus.datacenter.Item(0,nToken).iconFile;
   }
   // Ce que le joueur a de cette monnaie
   static function getOwned(oApi, nToken)
   {
      var oPlayer = oApi.datacenter.Player;
      if(nToken == undefined)
      {
         return oPlayer.Kama;
      }
      if(nToken == OGRINES)
      {
         return oPlayer.ogrines == undefined ? 0 : oPlayer.ogrines;
      }
      var nOwned = 0;
      var i = 0;
      while(i < oPlayer.Inventory.length)
      {
         if(oPlayer.Inventory[i].unicID == nToken)
         {
            nOwned += oPlayer.Inventory[i].Quantity;
         }
         i = i + 1;
      }
      return nOwned;
   }
   static function getName(oApi, nToken)
   {
      if(nToken == OGRINES)
      {
         return oApi.lang.getText("OGRINES");
      }
      return nToken == undefined ? oApi.lang.getText("KAMAS") : new dofus.datacenter.Item(0,nToken).name;
   }
}

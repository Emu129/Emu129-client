// Bouton d'un avantage VIP (EMU129-375) : montré à tous, grisé pour les autres. Le serveur vérifie et répond au clic.
class dofus.utils.VipPerk
{
   static var GREY = {ra:30,ga:30,ba:30,rb:110,gb:110,bb:110};
   static function show(oAPI, btn)
   {
      if(!oAPI.datacenter.Player.isVip)
      {
         new Color(btn).setTransform(GREY);
      }
   }
   static function getTooltip(oAPI, sText)
   {
      var sTooltip = oAPI.lang.getText(sText);
      return oAPI.datacenter.Player.isVip ? sTooltip : sTooltip + "\n" + oAPI.lang.getText("VIP_ONLY");
   }
}

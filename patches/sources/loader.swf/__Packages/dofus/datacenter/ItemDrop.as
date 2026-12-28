// Butin d'un monstre dans l'encyclopédie (EMU129-147) : un objet, avec ce qu'il faut pour l'obtenir.
class dofus.datacenter.ItemDrop extends dofus.datacenter.Item
{
   var _nRate;
   var _nThreshold;
   var _nMaximum;
   // En pour cent, avant la prospection
   static var RARE_RATE = 5;
   static var VERY_RARE_RATE = 1;
   function ItemDrop(nItemID, nRate, nThreshold, nMaximum)
   {
      super(0,nItemID,1);
      this._nRate = nRate;
      this._nThreshold = nThreshold;
      this._nMaximum = nMaximum;
   }
   // Prospection du groupe, ou du joueur seul : c'est elle que compte le serveur, pour le seuil comme pour la chance
   static function getTeamProspection()
   {
      var nTeam = Number(_global.API.ui.getUIComponent("Party").totalProspection);
      return nTeam > 0 ? nTeam : getOwnProspection();
   }
   static function getOwnProspection()
   {
      var nOwn = Number(_global.API.datacenter.Player.Discernment);
      return _global.isNaN(nOwn) ? 0 : nOwn;
   }
   function get rate()
   {
      return this._nRate;
   }
   function get isRare()
   {
      return this._nRate <= RARE_RATE;
   }
   function get isVeryRare()
   {
      return this._nRate < VERY_RARE_RATE;
   }
   function get isOutOfReach()
   {
      return getTeamProspection() < this._nThreshold;
   }
   function getInfosText()
   {
      var oLang = _global.API.lang;
      var nTeam = getTeamProspection();
      var aLines = [];
      if(this.isQuest)
      {
         aLines.push(oLang.getText("QUEST_ITEM"));
         aLines.push("");
      }
      aLines.push(oLang.getText("LOOT_DROP_BASE_RATE",[round(this._nRate)]));
      aLines.push(oLang.getText("LOOT_DROP_PROSPECTING_RATE",[round(Math.min(100,this._nRate * nTeam / 100))]));
      if(this._nThreshold > 0)
      {
         aLines.push(oLang.getText("LOOT_DROP_PROSPECTING_THRESHOLD",[this._nThreshold]));
      }
      var sTotal = oLang.getText("TOTAL_PROSPECTING",[nTeam]);
      var nOthers = nTeam - getOwnProspection();
      if(nOthers > 0)
      {
         sTotal += " (" + oLang.getText("VALUE_PLUS_VALUE_FROM_PARTY",[getOwnProspection(),nOthers]) + ")";
      }
      aLines.push(sTotal);
      aLines.push(oLang.getText("LOOT_DROP_MAX_PER_MONSTER",[this._nMaximum]));
      return aLines.join("\n");
   }
   static function round(nRate)
   {
      return String(Math.round(nRate * 1000) / 1000);
   }
}

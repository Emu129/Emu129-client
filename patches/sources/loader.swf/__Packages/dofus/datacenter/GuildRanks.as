// Noms des rangs de la guilde : ceux du jeu, ou ceux choisis par le meneur (EMU129-144)
class dofus.datacenter.GuildRanks
{
   var _aCustomNames;
   var api;
   function GuildRanks()
   {
      this.api = _global.API;
      this._aCustomNames = [];
   }
   // Le nom « 0 » remet le nom du jeu ; le rang -1 remet celui de tous les rangs
   function rename(nID, sName)
   {
      if(sName != "0")
      {
         this._aCustomNames[nID] = sName;
      }
      else if(nID == -1)
      {
         this._aCustomNames = [];
      }
      else
      {
         this._aCustomNames[nID] = undefined;
      }
   }
   function getName(nID)
   {
      var sName = this._aCustomNames[nID];
      return sName != undefined ? sName : this.api.lang.getRankInfos(nID).n;
   }
}

// Dégâts regroupés, comme dans Dofus Retro (EMU129-61) : une seule valeur par couleur pour les coups d'une même action
class emu129.battlefield.GroupedPoints
{
   static var GROUPING_DELAY = 50;
   var _mcBattlefield;
   var _nInterval;
   var _oBuffer;
   function GroupedPoints(mcBattlefield)
   {
      this._mcBattlefield = mcBattlefield;
      this._oBuffer = new Object();
   }
   function get api()
   {
      return this._mcBattlefield.api;
   }
   function isEnabled()
   {
      return this.api.datacenter.Game.isFight && this.api.kernel.OptionsManager.getOption("RegroupDamage");
   }
   function addValue(sID, sValue, nColor)
   {
      var sKey = sID + "|" + nColor;
      if(this._oBuffer[sKey] == undefined)
      {
         this._oBuffer[sKey] = {id:sID,color:nColor,value:0};
      }
      this._oBuffer[sKey].value += Number(sValue);
      _global.clearInterval(this._nInterval);
      this._nInterval = _global.setInterval(this,"show",GROUPING_DELAY);
   }
   function show()
   {
      _global.clearInterval(this._nInterval);
      var oBuffer = this._oBuffer;
      this._oBuffer = new Object();
      for(var sKey in oBuffer)
      {
         var oPoints = oBuffer[sKey];
         if(oPoints.value != 0 && this.api.datacenter.Sprites.getItemAt(oPoints.id) != undefined)
         {
            this._mcBattlefield.addSpritePoints(oPoints.id,String(oPoints.value),oPoints.color,true);
         }
      }
   }
}

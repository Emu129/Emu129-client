// Ligne d'un succès dans la fenêtre des récompenses en attente (EMU129-62)
class dofus.graphics.gapi.ui.achievements.AchievementRewardRow extends ank.gapi.core.UIBasicComponent
{
   var _lblKama;
   var _lblName;
   var _lblWinXP;
   var _mcList;
   var _oSlots;
   var _visible;
   var addToQueue;
   function AchievementRewardRow()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this._visible = false;
      this._oSlots = new dofus.graphics.gapi.ui.achievements.RewardSlots(_global.API,this);
      this.addToQueue({object:this._oSlots,method:this._oSlots.addListeners});
   }
   function setValue(bUsed, sSuggested, oAchievement)
   {
      this._visible = bUsed;
      if(!bUsed)
      {
         return undefined;
      }
      var sSeparator = _global.API.lang.getConfigText("THOUSAND_SEPARATOR");
      this._lblName.text = oAchievement.name;
      this._lblWinXP.text = new ank.utils.ExtendedString(oAchievement.experience).addMiddleChar(sSeparator,3);
      this._lblKama.text = new ank.utils.ExtendedString(oAchievement.kamas).addMiddleChar(sSeparator,3);
      this._oSlots.show(oAchievement);
   }
}

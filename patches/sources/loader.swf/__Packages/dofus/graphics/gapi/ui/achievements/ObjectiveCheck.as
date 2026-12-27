// Objectif d'un succès qui se coche (EMU129-62)
class dofus.graphics.gapi.ui.achievements.ObjectiveCheck extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnObjectiveState;
   var _oObjective;
   var _txtDescription;
   var addToQueue;
   var api;
   function ObjectiveCheck()
   {
      super();
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initData});
   }
   function initData()
   {
      var sText = this._oObjective.description;
      if(this._oObjective.achievementID != undefined)
      {
         sText += " (<u><a href=\"asfunction:onHref,viewAchievement," + this._oObjective.achievementID + "\">" + this.api.lang.getText("VIEW") + "</a></u>)";
      }
      this._txtDescription.text = sText;
      this._txtDescription.addEventListener("href",this);
      this._oObjective.addEventListener("objectiveChanged",this);
      this.objectiveChanged();
   }
   function onUnload()
   {
      this._oObjective.removeEventListener("objectiveChanged",this);
   }
   function objectiveChanged()
   {
      this._btnObjectiveState.selected = this._oObjective.isFinished == true;
      this._txtDescription._alpha = !this._oObjective.isFinished ? 100 : 50;
   }
   function href(oEvent)
   {
      dofus.graphics.gapi.ui.Achievements.open(this._oObjective.achievementID);
   }
}

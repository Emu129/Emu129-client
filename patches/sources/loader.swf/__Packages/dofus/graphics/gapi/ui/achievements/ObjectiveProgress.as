// Objectif d'un succès qui se compte (EMU129-62)
class dofus.graphics.gapi.ui.achievements.ObjectiveProgress extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _lblDescription;
   var _oObjective;
   var _pbProgress;
   var addToQueue;
   function ObjectiveProgress()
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
      this._pbProgress.maximum = this._oObjective.goal;
      this._oObjective.addEventListener("objectiveChanged",this);
      this.objectiveChanged();
   }
   function onUnload()
   {
      this._oObjective.removeEventListener("objectiveChanged",this);
   }
   function objectiveChanged()
   {
      var nProgression = this._oObjective.progression;
      this._pbProgress.value = nProgression;
      this._lblDescription.text = nProgression + "/" + this._oObjective.goal + (!this._oObjective.isNamedCount ? "" : " - " + this._oObjective.description);
   }
}

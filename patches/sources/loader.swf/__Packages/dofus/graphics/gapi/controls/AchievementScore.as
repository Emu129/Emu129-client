// Points de succès du personnage, en tête de la fenêtre (EMU129-62)
class dofus.graphics.gapi.controls.AchievementScore extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _txtScore;
   var addToQueue;
   var api;
   static var CLASS_NAME = "AchievementScore";
   function AchievementScore()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.api.datacenter.Player.Achievements.addEventListener("scoreChanged",this);
      this.addToQueue({object:this,method:this.scoreChanged});
   }
   function onUnload()
   {
      this.api.datacenter.Player.Achievements.removeEventListener("scoreChanged",this);
   }
   // Dimensions fixées par le symbole
   function size()
   {
   }
   function scoreChanged()
   {
      this._txtScore.text = String(this.api.datacenter.Player.Achievements.score);
   }
}

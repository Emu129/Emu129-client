// Onglet « Règles » de la fenêtre d'une saison : ce qui la distingue des autres serveurs.
class dofus.graphics.gapi.ui.seasonprogress.SeasonRules extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _txtRules;
   var addToQueue;
   var api;
   var attachMovie;
   var getNextHighestDepth;
   static var CLASS_NAME = "SeasonRules";
   function SeasonRules()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.attachMovie("Loader","_ldrBackground",this.getNextHighestDepth(),{scaleContent:false,contentPath:dofus.graphics.gapi.ui.SeasonProgress.getArt(this.api,"general")});
      this.attachMovie("TextArea","_txtRules",this.getNextHighestDepth(),{_x:8,_y:8,styleName:"WhiteLeftMediumTextArea",html:true,multiline:true,wordWrap:true,editable:false,selectable:false});
      this._txtRules.setSize(516,246);
      this.addToQueue({object:this,method:this.start});
   }
   function start()
   {
      this._txtRules.text = this.api.lang.getText("TEMPORIS_" + this.api.datacenter.Player.SeasonProgress.episode + "_RULES");
   }
}

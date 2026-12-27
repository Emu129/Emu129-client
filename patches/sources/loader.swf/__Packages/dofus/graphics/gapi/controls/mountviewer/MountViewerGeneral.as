// Onglet Général : nom, sexe, montable, sauvage (Dofus Retro, EMU129-145)
class dofus.graphics.gapi.controls.mountviewer.MountViewerGeneral extends dofus.graphics.gapi.controls.mountviewer.MountTab
{
   var _lblMountable;
   var _lblMountableValue;
   var _lblName;
   var _lblNameValue;
   var _lblSex;
   var _lblSexValue;
   var _lblWild;
   var _lblWildValue;
   function MountViewerGeneral()
   {
      super();
   }
   function initTexts()
   {
      this._lblName.text = this.api.lang.getText("NAME_BIG");
      this._lblSex.text = this.api.lang.getText("CREATE_SEX");
      this._lblMountable.text = this.api.lang.getText("MOUNTABLE");
      this._lblWild.text = this.api.lang.getText("WILD");
   }
   function refresh()
   {
      this._oMount.addEventListener("nameChanged",this);
      this._lblNameValue.text = this._oMount.name;
      this._lblSexValue.text = this.api.lang.getText(!this._oMount.sex ? "ANIMAL_MEN" : "ANIMAL_WOMEN");
      this._lblMountableValue.text = this.yesOrNo(this._oMount.mountable);
      this._lblWildValue.text = this.yesOrNo(this._oMount.wild);
   }
   function yesOrNo(bValue)
   {
      return this.api.lang.getText(!bValue ? "NO" : "YES");
   }
   function nameChanged(oEvent)
   {
      this._lblNameValue.text = this._oMount.name;
   }
}

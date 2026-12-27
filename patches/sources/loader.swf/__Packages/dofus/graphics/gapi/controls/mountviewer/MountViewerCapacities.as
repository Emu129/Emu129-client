// Onglet Capacités : la liste des capacités, expliquées au survol (Dofus Retro, EMU129-145)
class dofus.graphics.gapi.controls.mountviewer.MountViewerCapacities extends dofus.graphics.gapi.controls.mountviewer.MountTab
{
   var _lstList;
   function MountViewerCapacities()
   {
      super();
   }
   function addListeners()
   {
      this._lstList.addEventListener("itemRollOver",this);
      this._lstList.addEventListener("itemRollOut",this);
   }
   function refresh()
   {
      var eaCapacities = this._oMount.capacities;
      if(eaCapacities.length == 0)
      {
         eaCapacities = new ank.utils.ExtendedArray();
         eaCapacities.push({label:this.api.lang.getText("NO_CONDITIONS")});
      }
      this._lstList.dataProvider = eaCapacities;
   }
   function itemRollOver(oEvent)
   {
      var sText = this.api.lang.getMountCapacity(oEvent.row.item.data).d;
      if(sText.length > 0)
      {
         this.api.ui.showTooltip(sText,oEvent.row,-20);
      }
   }
   function itemRollOut(oEvent)
   {
      this.out();
   }
}

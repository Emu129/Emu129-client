// Onglet Effets : les bonus de la monture, avec leurs icônes et leurs couleurs (Dofus Retro, EMU129-145)
class dofus.graphics.gapi.controls.mountviewer.MountViewerEffects extends dofus.graphics.gapi.controls.mountviewer.MountTab
{
   var _lstList;
   function MountViewerEffects()
   {
      super();
   }
   function refresh()
   {
      var aEffects = this._oMount.effects;
      var eaRows = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < aEffects.length)
      {
         eaRows.push(aEffects[i]);
         i = i + 1;
      }
      if(eaRows.length == 0)
      {
         eaRows.push({label:this.api.lang.getText("NONE")});
      }
      this._lstList.dataProvider = eaRows;
   }
}

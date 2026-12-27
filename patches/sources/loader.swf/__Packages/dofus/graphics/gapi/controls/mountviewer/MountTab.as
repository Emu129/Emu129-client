// Ce que partagent les onglets de la fiche d'une monture (le SWF la
// crée avant eux, dans l'ordre des noms) : ils gardent leur monture et se remplissent
// quand ils sont prêts (Dofus Retro, EMU129-145)
class dofus.graphics.gapi.controls.mountviewer.MountTab extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _oMount;
   function MountTab()
   {
      super();
   }
   function set mount(oMount)
   {
      this._oMount = oMount;
      if(this.initialized)
      {
         this.refresh();
      }
   }
   function get mount()
   {
      return this._oMount;
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.refresh});
   }
   function addListeners()
   {
   }
   function initTexts()
   {
   }
   function refresh()
   {
   }
   function format(nValue)
   {
      return new ank.utils.ExtendedString(nValue).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}

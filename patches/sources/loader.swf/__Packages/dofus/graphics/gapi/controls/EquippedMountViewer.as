// Monture équipée, montrée dans l'inventaire à la place du personnage (Dofus Retro, EMU129-145)
class dofus.graphics.gapi.controls.EquippedMountViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnDissociate;
   var _btnFeed;
   var _ctrItem;
   var _lblEnergyTitle;
   var _lblLevel;
   var _lblLevelTitle;
   var _oMount;
   var _pbEnergy;
   static var CLASS_NAME = "EquippedMountViewer";
   function EquippedMountViewer()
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
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.refresh});
   }
   function addListeners()
   {
      this._pbEnergy.addEventListener("over",this);
      this._pbEnergy.addEventListener("out",this);
      this._btnFeed.addEventListener("click",this);
      this._ctrItem.addEventListener("onContentLoaded",this);
   }
   function initTexts()
   {
      this._lblLevelTitle.text = this.api.lang.getText("LEVEL");
      this._lblEnergyTitle.text = this.api.lang.getText("ENERGY");
      this._btnDissociate.label = this.api.lang.getText("DISSOCIATE");
      this._btnFeed.label = this.api.lang.getText("FEED_WORD");
      // Les harnachements n'existent pas en 1.29
      this._btnDissociate.enabled = false;
   }
   function refresh()
   {
      this._ctrItem.contentData = this._oMount;
      this._lblLevel.text = String(this._oMount.level);
      this._pbEnergy.minimum = 0;
      this._pbEnergy.maximum = this._oMount.energyMax;
      this._pbEnergy.value = this._oMount.energy;
      this._btnFeed.enabled = this._oMount.energy < this._oMount.energyMax;
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnFeed)
      {
         this.api.ui.loadUIComponent("ChooseFeed","ChooseFeed",{itemsType:["isFoodForMount"],item:this._oMount});
      }
   }
   function over(oEvent)
   {
      this.api.ui.showTooltip(this._oMount.format(this._oMount.energy) + " / " + this._oMount.format(this._oMount.energyMax),oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
   function onContentLoaded(oEvent)
   {
      this._oMount.paint(oEvent.content);
   }
}

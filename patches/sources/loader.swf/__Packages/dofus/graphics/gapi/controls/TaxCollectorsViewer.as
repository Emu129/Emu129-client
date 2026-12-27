class dofus.graphics.gapi.controls.TaxCollectorsViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnHireTaxCollector;
   var _dgTaxCollectors;
   var _lblCount;
   var _lblDescription;
   var _lblHowDefend;
   var addToQueue;
   static var CLASS_NAME = "TaxCollectorsViewer";
   function TaxCollectorsViewer()
   {
      super();
   }
   function set taxCollectors(eaTaxCollectors)
   {
      this.updateData(eaTaxCollectors);
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
   }
   function initTexts()
   {
      this._dgTaxCollectors.columnsNames = ["",this.api.lang.getText("NAME_BIG") + " / " + this.api.lang.getText("LOCALISATION"),this.api.lang.getText("ATTACKERS_SMALL"),this.api.lang.getText("DEFENDERS")];
      this._lblDescription.text = this.api.lang.getText("GUILD_TAXCOLLECTORS_LIST");
      this._lblHowDefend.text = this.api.lang.getText("HELP_HOW_DEFEND_TAX_SHORT");
   }
   function updateData(eaTaxCollectors)
   {
      var oGuild = this.api.datacenter.Player.guildInfos;
      this._lblCount.text = this.api.lang.getText("GUILD_TAX_COUNT",[oGuild.taxCount,oGuild.taxCountMax]);
      eaTaxCollectors.sortOn(["sortState","startDate"],Array.NUMERIC | Array.DESCENDING);
      this._dgTaxCollectors.dataProvider = eaTaxCollectors;
      this._btnHireTaxCollector.enabled = oGuild.playerRights.canHireTaxCollector && (oGuild.taxCount < oGuild.taxCountMax && !this.api.datacenter.Player.cantInteractWithTaxCollector);
   }
   // L'embauche d'un percepteur est ici depuis Dofus Retro, et non plus avec les boosts (EMU129-144)
   function addListeners()
   {
      this._btnHireTaxCollector.label = this.api.lang.getText("HIRE_TAXCOLLECTOR");
      this._btnHireTaxCollector.addEventListener("click",this);
      this._btnHireTaxCollector.addEventListener("over",this);
      this._btnHireTaxCollector.addEventListener("out",this);
   }
   function getFormattedCost()
   {
      return new ank.utils.ExtendedString(this.api.datacenter.Player.guildInfos.taxcollectorHireCost).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
   function click(oEvent)
   {
      var oPlayer = this.api.datacenter.Player;
      if(oPlayer.guildInfos.taxcollectorHireCost <= oPlayer.Kama)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("DO_YOU_HIRE_TAXCOLLECTOR",[this.getFormattedCost()]),"CAUTION_YESNO",{name:"GuildTaxCollector",listener:this});
      }
      else
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("NOT_ENOUGTH_RICH_TO_HIRE_TAX"),"ERROR_BOX");
      }
   }
   function over(oEvent)
   {
      this.gapi.showTooltip(this.api.lang.getText("COST") + " : " + this.getFormattedCost() + " " + this.api.lang.getText("KAMAS"),oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function yes(oEvent)
   {
      this.api.network.Guild.hireTaxCollector();
   }
}

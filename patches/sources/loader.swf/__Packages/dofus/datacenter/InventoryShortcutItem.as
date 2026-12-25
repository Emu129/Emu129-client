// Raccourci d'objet de la barre, comme dans Dofus Retro (EMU129-129) : il désigne un objet par son modèle et ses
// effets, l'objet lui-même reste dans le sac. Il se présente comme un objet pour les cases et les infobulles.
class dofus.datacenter.InventoryShortcutItem extends Object
{
   var api;
   var _nPosition;
   var _nUnicID;
   var _sEffects;
   var _oModel;
   function InventoryShortcutItem(nPosition, nUnicID, sEffects)
   {
      super();
      this.api = _global.API;
      this._nPosition = nPosition;
      this._nUnicID = nUnicID;
      this._sEffects = sEffects;
      // Pour le nom et l'icône, quand le personnage n'a plus l'objet
      this._oModel = new dofus.datacenter.Item(-1,nUnicID,0,-1,sEffects);
   }
   function get isShortcut()
   {
      return true;
   }
   function get position()
   {
      return this._nPosition;
   }
   // Objet du personnage : mêmes effets de préférence, sinon même modèle (les effets d'un familier ou d'une arme
   // éthérée changent). Un objet porté passe avant le même dans le sac.
   function get ownedItem()
   {
      var aInventory = this.api.datacenter.Player.Inventory;
      var oBest;
      var nBest = -1;
      var i = 0;
      while(i < aInventory.length)
      {
         var oItem = aInventory[i];
         if(oItem.unicID == this._nUnicID)
         {
            var nScore = (String(oItem.compressedEffects) == String(this._sEffects) ? 2 : 0) + (oItem.position != -1 ? 1 : 0);
            if(nScore > nBest)
            {
               nBest = nScore;
               oBest = oItem;
            }
         }
         i = i + 1;
      }
      return oBest;
   }
   function get item()
   {
      var oItem = this.ownedItem;
      return oItem == undefined ? this._oModel : oItem;
   }
   function get isOwned()
   {
      return this.ownedItem != undefined;
   }
   function get isEquipped()
   {
      var oItem = this.ownedItem;
      return oItem != undefined && oItem.position != -1;
   }
   function get label()
   {
      var oItem = this.ownedItem;
      if(oItem == undefined)
      {
         return "0";
      }
      if(oItem.position != -1)
      {
         return this.api.lang.getText("SHORTCUT_EQUIPPED");
      }
      return oItem.Quantity > 1 ? String(oItem.Quantity) : "";
   }
   function get ID()
   {
      return this.ownedItem.ID;
   }
   function get unicID()
   {
      return this._nUnicID;
   }
   function get name()
   {
      return this.item.name;
   }
   function get style()
   {
      return this.item.style;
   }
   function get iconFile()
   {
      return this.item.iconFile;
   }
   function get params()
   {
      return this.item.params;
   }
   function get canUse()
   {
      return this.isOwned && this.item.canUse;
   }
   function get canTarget()
   {
      return this.isOwned && this.item.canTarget;
   }
}

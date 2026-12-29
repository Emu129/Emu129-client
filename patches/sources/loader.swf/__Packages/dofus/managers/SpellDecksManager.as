// Les decks de la saison Parchomancie (EMU129-300). Le deck choisi est la barre de sorts du joueur : seuls son numéro et
// les noms sont gardés ici. Hors de cette saison, il n'y a pas de deck.
class dofus.managers.SpellDecksManager
{
   var addEventListener;
   var removeEventListener;
   var dispatchEvent;
   var _aNames;
   var _nCurrent;
   // Cases d'un deck : les premières de la barre de sorts
   static var CAPACITY = 14;
   function SpellDecksManager()
   {
      mx.events.EventDispatcher.initialize(this);
      this._aNames = [];
      this._nCurrent = 0;
   }
   function get isOpen()
   {
      return this._aNames.length > 0;
   }
   function get length()
   {
      return this._aNames.length;
   }
   function get current()
   {
      return this._nCurrent;
   }
   function getName(nDeckID)
   {
      return this._aNames[nDeckID];
   }
   function setDecks(nCurrent, aNames)
   {
      this._nCurrent = nCurrent;
      this._aNames = aNames;
      this.dispatchEvent({type:"decksChanged"});
   }
   function rename(nDeckID, sName)
   {
      this._aNames[nDeckID] = sName;
      this.dispatchEvent({type:"decksChanged"});
   }
}

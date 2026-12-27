class dofus.datacenter.GuildRights extends Object
{
   var _nRights;
   function GuildRights(nRights)
   {
      super();
      this._nRights = nRights;
   }
   function get value()
   {
      return this._nRights;
   }
   function set value(nValue)
   {
      this._nRights = nValue;
   }
   function get isBoss()
   {
      return (this._nRights & 1) == 1;
   }
   function get canManageBoost()
   {
      return this.isBoss || (this._nRights & 2) == 2;
   }
   function get canManageRights()
   {
      return this.isBoss || (this._nRights & 4) == 4;
   }
   function get canInvite()
   {
      return this.isBoss || (this._nRights & 8) == 8;
   }
   function get canBann()
   {
      return this.isBoss || (this._nRights & 0x10) == 16;
   }
   function get canManageXPContitribution()
   {
      return this.isBoss || (this._nRights & 0x20) == 32;
   }
   function get canManageRanks()
   {
      return this.isBoss || (this._nRights & 0x40) == 64;
   }
   function get canHireTaxCollector()
   {
      return this.isBoss || (this._nRights & 0x80) == 128;
   }
   function get canManageOwnXPContitribution()
   {
      return this.isBoss || (this._nRights & 0x0100) == 256;
   }
   function get canCollect()
   {
      return this.isBoss || (this._nRights & 0x0200) == 512;
   }
   function get canUseMountPark()
   {
      return this.isBoss || (this._nRights & 0x1000) == 4096;
   }
   function get canArrangeMountPark()
   {
      return this.isBoss || (this._nRights & 0x2000) == 8192;
   }
   function get canManageOtherMount()
   {
      return this.isBoss || (this._nRights & 0x4000) == 16384;
   }
   // Droits ajoutés par Dofus Retro (EMU129-144)
   function get canPriorityDefendTaxCollector()
   {
      return this.has(32768);
   }
   function get canCollectOwnTaxCollector()
   {
      return this.has(65536);
   }
   function get canEditGuildNotes()
   {
      return this.has(131072);
   }
   function get canEditGuildInformations()
   {
      return this.has(262144);
   }
   function has(nRight)
   {
      return this.isBoss || (this._nRights & nRight) == nRight;
   }
}

class dofus.datacenter.MountPark extends Object
{
   var areaName;
   var coordinates;
   var guildEmblem;
   var guildName;
   var items;
   var mapID;
   var mounts;
   var owner;
   var price;
   var size;
   var sortArea;
   var sortMounts;
   var subareaName;
   function MountPark(nOwner, nPrice, nSize, nItems, sGuildName, oGuildEmblem)
   {
      super();
      this.owner = nOwner;
      this.price = nPrice;
      this.size = nSize;
      this.items = nItems;
      this.guildName = sGuildName;
      this.guildEmblem = oGuildEmblem;
   }
   function get isPublic()
   {
      return this.owner == -1;
   }
   function get hasNoOwner()
   {
      return this.owner == 0;
   }
   function isMine(oApi)
   {
      return this.guildName == oApi.datacenter.Player.guildInfos.name;
   }
}

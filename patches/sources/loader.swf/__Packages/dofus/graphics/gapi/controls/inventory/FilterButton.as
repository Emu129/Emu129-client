// Petit bouton à bascule des fenêtres d'objets (filtres, recherche), créé à la place que lui donne Dofus Retro.
class dofus.graphics.gapi.controls.inventory.FilterButton
{
   static var SIZE = 18;
   static function create(mcOwner, sName, nX, nY, sIcon, nSize)
   {
      mcOwner.attachMovie("Button",sName,mcOwner.getNextHighestDepth(),{_x:nX,_y:nY,backgroundDown:"ButtonToggleDown",backgroundUp:"ButtonToggleUp",styleName:"FilterButton",toggle:true,label:"",icon:sIcon});
      var btn = mcOwner[sName];
      if(nSize == undefined)
      {
         nSize = SIZE;
      }
      btn.setSize(nSize,nSize);
      return btn;
   }
}

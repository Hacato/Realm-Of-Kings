local s,id=GetID()
Duel.LoadScript("necromantic.lua")
local N=Necromantic
function s.initial_effect(c)
 local tg,op=N.search(function(tc) return N.rit(tc) or N.rspell(tc) end,LOCATION_DECK)
 N.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_HAND,id,0,tg,op,nil,Cost.SelfDiscard,CATEGORY_TOHAND|CATEGORY_SEARCH)
 N.material(c,id,function(rc)
  local e=N.grant(rc,EFFECT_TYPE_IGNITION,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
   if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
   Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
  end,function(e,tp) Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY);local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil);if #g>0 then Duel.Destroy(g,REASON_EFFECT) end end,nil,nil,nil,nil,CATEGORY_DESTROY)
  e:SetCountLimit(1)
 end)
end

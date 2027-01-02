local s,id=GetID()
Duel.LoadScript("nemleria_custom.lua")
local N=NemleriaCustom
s.listed_series={N.SET}
s.listed_names={N.DREAM}
function s.initial_effect(c)
 local function tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,id,N.SET,TYPE_MONSTER|TYPE_EFFECT,0,0,10,RACE_BEAST,ATTRIBUTE_DARK) end end
 N.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN,nil,0,nil,tg,function(e,tp)
  if not c:IsRelateToEffect(e) or not tg(e,tp,nil,nil,nil,nil,nil,nil,0) then return end
  c:AddMonsterAttribute(TYPE_EFFECT,ATTRIBUTE_DARK,RACE_BEAST,10,0,0)
  if Duel.SpecialSummonStep(c,0,tp,tp,true,false,POS_FACEUP) then
   N.single(c,EFFECT_UPDATE_ATTACK,function(e) return (N.fd(e:GetHandlerPlayer())+N.fd(1-e:GetHandlerPlayer()))*500 end,N.RESET)
   N.single(c,EFFECT_UPDATE_DEFENSE,function(e) return (N.fd(e:GetHandlerPlayer())+N.fd(1-e:GetHandlerPlayer()))*500 end,N.RESET)
   local es=N.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,1,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end end,function(e,tp) N.pop(e,tp,"destroy") end,nil,N.banishcost(2),CATEGORY_DESTROY);es:SetReset(N.RESET)
   c:AddMonsterAttributeComplete()
  end;Duel.SpecialSummonComplete()
 end,nil,nil,CATEGORY_SPECIAL_SUMMON)
end

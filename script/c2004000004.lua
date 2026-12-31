local s,id=GetID()
Duel.LoadScript("nemleria_custom.lua")
local N=NemleriaCustom
s.listed_series={N.SET}
s.listed_names={N.DREAM}
function s.initial_effect(c)
 N.creator(c,id,"hand")
 local f=function(tc) return tc:IsFaceup() and N.card(tc) end
 N.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,2,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(tp) and chkc:IsOnField() and f(chkc) end
  if chk==0 then return Duel.GetCurrentChain()>0 and Duel.IsExistingTarget(f,tp,LOCATION_ONFIELD,0,1,nil) end
  e:SetLabel(Duel.GetCurrentChain());Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_ONFIELD,0,1,1,nil)
 end,function(e,tp)
  local tc=Duel.GetFirstTarget();if not tc or not tc:IsRelateToEffect(e) then return end
  local effects={};for i=1,e:GetLabel() do local te=Duel.GetChainInfo(i,CHAININFO_TRIGGERING_EFFECT);if te then effects[te]=true end end
  local es=Effect.CreateEffect(c);es:SetType(EFFECT_TYPE_SINGLE);es:SetCode(EFFECT_IMMUNE_EFFECT);es:SetValue(function(e,te) return effects[te]==true end);es:SetReset(N.RESET|RESET_CHAIN);tc:RegisterEffect(es)
 end,function(e,tp) return N.dream(tp) end,N.banishcost(2),nil,EFFECT_FLAG_CARD_TARGET)
end

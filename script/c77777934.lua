local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.rankspellproc(c,id,1,false,false,"duel",function(e,tp,tc,eg,ep,ev,re,r,rp)
 local function f(x)
  if not W.rum(x) or x:IsCode(id) or not x:IsAbleToRemove() then return false end
  local te=x:GetActivateEffect();if not te or te:GetCode()~=EVENT_FREE_CHAIN then return false end
  local con,cost,tg,op=te:GetCondition(),te:GetCost(),te:GetTarget(),te:GetOperation()
  return op and (not con or con(e,tp,eg,ep,ev,re,r,rp)) and (not cost or cost(e,tp,eg,ep,ev,re,r,rp,0)) and (not tg or tg(e,tp,eg,ep,ev,re,r,rp,0))
 end
 if not Duel.IsExistingMatchingCard(aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,nil) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);local x=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 if not x then return end;local te=x:GetActivateEffect();if Duel.Remove(x,POS_FACEUP,REASON_EFFECT)==0 then return end
 local cost,tg,op=te:GetCost(),te:GetTarget(),te:GetOperation()
 Duel.ClearTargetCard();e:SetCategory(te:GetCategory());e:SetProperty(te:GetProperty())
 if cost then cost(e,tp,eg,ep,ev,re,r,rp,1) end
 if tg then tg(e,tp,eg,ep,ev,re,r,rp,1) end
 if op then op(e,tp,eg,ep,ev,re,r,rp) end
 end)
end

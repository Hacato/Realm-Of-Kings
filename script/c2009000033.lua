local s,id=GetID()
Duel.LoadScript("rose_custom.lua")
local R=RoseCustom
s.listed_series={R.SET,R.DRAGON}
function s.initial_effect(c)
 R.sync(c)
 local e=Effect.CreateEffect(c);e:SetType(EFFECT_TYPE_SINGLE);e:SetCode(EFFECT_UPDATE_ATTACK);e:SetProperty(EFFECT_FLAG_SINGLE_RANGE);e:SetRange(LOCATION_MZONE);e:SetCondition(function(e) return Duel.IsExistingMatchingCard(aux.FaceupFilter(R.rose),e:GetHandlerPlayer(),LOCATION_MZONE,0,1,c) end);e:SetValue(600);c:RegisterEffect(e)
 R.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,id,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local g=Duel.GetFieldGroup(tp,0,LOCATION_SZONE|LOCATION_FZONE);if chk==0 then return #g>0 end;Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
 end,function(e,tp) Duel.Destroy(Duel.GetFieldGroup(tp,0,LOCATION_SZONE|LOCATION_FZONE),REASON_EFFECT) end,nil,nil,CATEGORY_DESTROY,EFFECT_FLAG_DELAY)
 R.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,1,{id,1},function(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
  if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_ONFIELD) and chkc:IsAbleToGrave() end
  if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToGrave,tp,0,LOCATION_ONFIELD,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE);local g=Duel.SelectTarget(tp,Card.IsAbleToGrave,tp,0,LOCATION_ONFIELD,1,2,nil);Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,#g,0,0)
 end,function(e,tp) local g=Duel.GetTargetCards(e);if #g>0 then Duel.SendtoGrave(g,REASON_EFFECT) end end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
  local f=function(tc) return tc:IsRace(RACE_PLANT|RACE_DRAGON) and tc:IsAbleToRemoveAsCost() end
  if chk==0 then return Duel.IsExistingMatchingCard(f,tp,LOCATION_GRAVE,0,1,nil) end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE);Duel.Remove(Duel.SelectMatchingCard(tp,f,tp,LOCATION_GRAVE,0,1,1,nil),POS_FACEUP,REASON_COST)
 end,CATEGORY_TOGRAVE,EFFECT_FLAG_CARD_TARGET)
end

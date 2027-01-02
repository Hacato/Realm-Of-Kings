--Deku Flower
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_FREE_CHAIN)
 e:SetCost(s.cost)
 e:SetOperation(s.actop)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_BE_BATTLE_TARGET)
 e1:SetRange(LOCATION_SZONE)
 e1:SetTargetRange(LOCATION_MZONE,0)
 e1:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_LINK))
 e1:SetValue(1)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e2:SetValue(aux.tgoval)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_PHASE|PHASE_STANDBY)
 e3:SetRange(LOCATION_SZONE)
 e3:SetCountLimit(1)
 e3:SetCondition(s.stcon)
 e3:SetOperation(s.stop)
 c:RegisterEffect(e3)
 e:SetLabelObject(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,0))
 e4:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_DESTROY)
 e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e4:SetCode(EVENT_DESTROYED)
 e4:SetCountLimit(1,id)
 e4:SetTarget(s.sptg)
 e4:SetOperation(s.spop)
 c:RegisterEffect(e4)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.CheckReleaseGroupCost(tp,Card.IsType,1,false,nil,nil,TYPE_LINK) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)
 local g=Duel.SelectReleaseGroupCost(tp,Card.IsType,1,1,false,nil,nil,TYPE_LINK)
 Duel.Release(g,REASON_COST)
end
function s.actop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 c:SetTurnCounter(0)
 e:GetLabelObject():SetLabel(Duel.IsTurnPlayer(tp) and Duel.GetCurrentPhase()==PHASE_STANDBY and Duel.GetTurnCount() or -1)
end
function s.stcon(e,tp,eg,ep,ev,re,r,rp)
 return Duel.IsTurnPlayer(tp) and Duel.GetTurnCount()~=e:GetLabel()
end
function s.stop(e,tp,eg,ep,ev,re,r,rp)
 local c=e:GetHandler()
 local ct=c:GetTurnCounter()+1
 c:SetTurnCounter(ct)
 if ct>=2 then Duel.Destroy(c,REASON_EFFECT) end
end
function s.spfilter(c,e,tp)
 return c:IsRace(RACE_PLANT) and c:IsType(TYPE_LINK) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
  and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
  Duel.BreakEffect()
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,1,nil)
  if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
 end
end

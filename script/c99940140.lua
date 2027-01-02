-- NGNL Teto
local s,id=GetID()
s.listed_series={0x994}
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_MOVE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e:SetCondition(function(e) local c=e:GetHandler() return c:IsLocation(LOCATION_PZONE) and not c:IsPreviousLocation(LOCATION_PZONE) end)
 e:SetOperation(s.scale)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetCategory(CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON)
 e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e1:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
 e1:SetCode(EVENT_TO_HAND)
 e1:SetRange(LOCATION_MZONE)
 e1:SetCountLimit(1)
 e1:SetCondition(s.condition)
 e1:SetTarget(s.target)
 e1:SetOperation(s.operation)
 c:RegisterEffect(e1)
end
function s.ng(c) return c:IsSetCard(0x994) end
function s.scale(e,tp)
 local c=e:GetHandler()
 local n=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_CHANGE_LSCALE)
 e1:SetValue(n)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_CHANGE_RSCALE)
 c:RegisterEffect(e2)
 Pendulum.GrantAdditionalPendulumSummon(c,s.ng,tp,LOCATION_HAND|LOCATION_EXTRA,aux.Stringid(id,0),aux.Stringid(id,0),id)
end
function s.condition(e,tp,eg)
 return eg:IsExists(Card.IsControler,1,nil,1-tp) and not (Duel.IsTurnPlayer(1-tp) and Duel.IsPhase(PHASE_DRAW))
end
function s.both(tp)
 local a,b=Duel.GetFieldCard(tp,LOCATION_PZONE,0),Duel.GetFieldCard(tp,LOCATION_PZONE,1)
 return a and b and s.ng(a) and s.ng(b)
end
function s.replace(c,tc)
 return s.ng(c) and c:IsType(TYPE_PENDULUM) and not c:IsCode(tc:GetCode()) and not c:IsForbidden() and (not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup())
end
function s.canreturn(c,tp)
 return c:IsAbleToHand() and Duel.IsExistingMatchingCard(s.replace,tp,LOCATION_DECK|LOCATION_EXTRA,0,1,nil,c)
end
function s.cansummon(c,e,tp)
 return s.both(tp) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.filter(c,e,tp)
 return s.ng(c) and (s.canreturn(c,tp) or s.cansummon(c,e,tp))
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_PZONE) and s.filter(chkc,e,tp) end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_PZONE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_PZONE,0,1,1,nil,e,tp)
end
function s.operation(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsLocation(LOCATION_PZONE) then return end
 local b1=s.canreturn(tc,tp)
 local b2=s.cansummon(tc,e,tp)
 if not b1 and not b2 then return end
 if b2 and (not b1 or Duel.SelectYesNo(tp,aux.Stringid(id,2))) then
  Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
 elseif Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) and Duel.CheckPendulumZones(tp) then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
  local g=Duel.SelectMatchingCard(tp,s.replace,tp,LOCATION_DECK|LOCATION_EXTRA,0,1,1,nil,tc)
  if #g>0 then Duel.MoveToField(g:GetFirst(),tp,tp,LOCATION_PZONE,POS_FACEUP,true) end
 end
end

--Fancy HERO Celestina
local s,id=GetID()
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e:SetCode(EVENT_REMOVE)
 e:SetOperation(s.reg)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
 e2:SetRange(LOCATION_REMOVED)
 e2:SetCode(EVENT_PHASE|PHASE_STANDBY)
 e2:SetCondition(s.con)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_FIELD)
 e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
 e3:SetCode(EFFECT_CANNOT_REMOVE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetTargetRange(0,1)
 e3:SetTarget(s.rmlimit)
 c:RegisterEffect(e3)
end
s.listed_series={0x9008}
function s.reg(e,tp)
 local c=e:GetHandler()
 if c:IsFaceup() and c:IsPreviousLocation(LOCATION_HAND|LOCATION_GRAVE) and c:IsReason(REASON_EFFECT) then
  local due=Duel.GetTurnCount()+(Duel.IsTurnPlayer(tp) and (Duel.IsPhase(PHASE_DRAW) and 2 or 4) or 3)
  c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1,due)
 end
end
function s.con(e,tp)
 return Duel.IsTurnPlayer(tp) and e:GetHandler():GetFlagEffectLabel(id)==Duel.GetTurnCount()
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 e:GetHandler():ResetFlagEffect(id)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) then Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP) end
end
function s.rmlimit(e,c,tp,r)
 return c:IsSetCard(0x9008) and c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsControler(e:GetHandlerPlayer()) and not c:IsImmuneToEffect(e) and r&REASON_EFFECT>0
end

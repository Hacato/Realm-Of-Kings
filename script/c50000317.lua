--Golden Dragon of the Dragon Balls - Shenron
local s,id=GetID()
function s.initial_effect(c)
 Pendulum.AddProcedure(c)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_SELF_DESTROY)
 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_PZONE)
 e1:SetCondition(s.sdcon)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetRange(LOCATION_MZONE)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_ATKCHANGE)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetRange(LOCATION_PZONE)
 e3:SetCountLimit(1,id)
 e3:SetTarget(s.atktg)
 e3:SetOperation(s.atkop)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_SINGLE)
 e4:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e4:SetRange(LOCATION_MZONE)
 e4:SetValue(aux.tgoval)
 c:RegisterEffect(e4)
 local e5=Effect.CreateEffect(c)
 e5:SetDescription(aux.Stringid(id,1))
 e5:SetCategory(CATEGORY_REMOVE)
 e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e5:SetCode(EVENT_DAMAGE_STEP_END)
 e5:SetCondition(s.rmcon)
 e5:SetTarget(s.rmtg)
 e5:SetOperation(s.rmop)
 c:RegisterEffect(e5)
 local e6=Effect.CreateEffect(c)
 e6:SetDescription(aux.Stringid(id,2))
 e6:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e6:SetCode(EVENT_BATTLE_DAMAGE)
 e6:SetCondition(function(e,tp,eg,ep) return ep==1-tp end)
 e6:SetTarget(s.sptg)
 e6:SetOperation(s.spop)
 c:RegisterEffect(e6)
end
s.listed_names={50000312}
function s.sdcon(e)
 return not Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,50000312),e:GetHandlerPlayer(),LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
function s.atkfilter(c)
 return c:IsFaceup() and c:IsMonster()
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.atkfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
 Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_SET_ATTACK_FINAL)
 e1:SetValue(tc:GetAttack()*2)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_STANDBY|RESET_SELF_TURN)
 tc:RegisterEffect(e1)
end
function s.rmcon(e,tp)
 local bc=e:GetHandler():GetBattleTarget()
 return bc and bc:IsOnField() and bc:IsRelateToBattle()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local bc=e:GetHandler():GetBattleTarget()
 if chk==0 then return bc and bc:IsAbleToRemove() end
 e:SetLabelObject(bc)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,bc,1,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
 local bc=e:GetLabelObject()
 if bc and bc:IsRelateToBattle() and bc:IsOnField() then Duel.Remove(bc,POS_FACEUP,REASON_EFFECT) end
end
function s.spfilter(c,e,tp)
 return c:IsRace(RACE_FIEND) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp):GetFirst()
 if tc then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end

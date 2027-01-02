--Zaborg the Thunder Monarchs
local s,id=GetID()
local original=51945556
local race=RACE_THUNDER
local sttype=TYPE_SPELL
function s.initial_effect(c)
 aux.AddNormalSummonProcedure(c,true,true,1,1,SUMMON_TYPE_TRIBUTE,aux.Stringid(id,0),Card.IsTributeSummoned)
 aux.AddNormalSetProcedure(c,true,true,1,1,SUMMON_TYPE_TRIBUTE,aux.Stringid(id,0),Card.IsTributeSummoned)
 local e1=Effect.CreateEffect(c)
 e1:SetDescription(aux.Stringid(id,1))
 e1:SetCategory(CATEGORY_SUMMON)
 e1:SetType(EFFECT_TYPE_IGNITION)
 e1:SetRange(LOCATION_HAND)
 e1:SetCountLimit(1,id)
 e1:SetCondition(s.nscon)
 e1:SetCost(s.nscost)
 e1:SetTarget(s.nstg)
 e1:SetOperation(s.nsop)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,2))
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SUMMON_SUCCESS)
 e2:SetCondition(function(e) return e:GetHandler():IsTributeSummoned() end)
 e2:SetTarget(s.destg)
 e2:SetOperation(s.desop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_TO_GRAVE)
 e3:SetOperation(s.mark)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,3))
 e4:SetCategory(CATEGORY_TOHAND|CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN)
 e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e4:SetCode(EVENT_PHASE|PHASE_STANDBY)
 e4:SetRange(LOCATION_GRAVE)
 e4:SetCountLimit(1)
 e4:SetCondition(s.reccon)
 e4:SetTarget(s.rectg)
 e4:SetOperation(s.recop)
 c:RegisterEffect(e4)
end
s.listed_names={original}
s.listed_series={SET_MONARCH}
function s.nscon(e,tp)
 return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsRace,race),tp,LOCATION_MZONE,0,1,nil)
end
function s.nscost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.ConfirmCards(1-tp,e:GetHandler())
 Duel.ShuffleHand(tp)
end
function s.nstg(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:IsSummonable(true,nil) end
 Duel.SetOperationInfo(0,CATEGORY_SUMMON,c,1,tp,0)
end
function s.nsop(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:IsSummonable(true,nil) then Duel.Summon(tp,c,true,nil) end
end
function s.desfilter(c)
 return c:IsMonster()
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.desop(e,tp)
 local g=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
 if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
end
function s.mark(e,tp)
 local c=e:GetHandler()
 local ct=(Duel.IsTurnPlayer(tp) and Duel.GetCurrentPhase()<=PHASE_STANDBY) and 2 or 1
 c:ResetFlagEffect(id)
 c:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_STANDBY|RESET_SELF_TURN,0,ct,Duel.GetTurnCount())
end
function s.reccon(e,tp)
 local c=e:GetHandler()
 local turn=c:GetFlagEffectLabel(id)
 return Duel.IsTurnPlayer(tp) and turn~=nil and Duel.GetTurnCount()>turn
end
function s.recfilter(c)
 return (c:IsCode(original) or (c:IsSetCard(SET_MONARCH) and c:IsType(sttype))) and c:IsAbleToHand()
end
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.recfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.recfilter,tp,LOCATION_GRAVE,0,1,nil) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,22404676,0,TYPES_TOKEN,800,1000,1,RACE_THUNDER,ATTRIBUTE_LIGHT,POS_FACEUP_DEFENSE) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local g=Duel.SelectTarget(tp,s.recfilter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
function s.recop(e,tp)
 local tc=Duel.GetFirstTarget()
 if not tc or not tc:IsRelateToEffect(e) then return end
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not Duel.IsPlayerCanSpecialSummonMonster(tp,22404676,0,TYPES_TOKEN,800,1000,1,RACE_THUNDER,ATTRIBUTE_LIGHT,POS_FACEUP_DEFENSE) then return end
 local token=Duel.CreateToken(tp,22404676)
 if Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP_DEFENSE)>0 and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 then
  Duel.ConfirmCards(1-tp,tc)
 end
end

--Hatsune Miku - First Sound
local s,id=GetID()
function s.initial_effect(c)
 Synchro.AddProcedure(c,nil,1,1,Synchro.NonTunerEx(Card.IsRace,RACE_CYBERSE),1,99)
 c:EnableReviveLimit()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_FIELD)
 e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
 e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetTargetRange(LOCATION_MZONE,0)
 e1:SetTarget(function(e,c) return c~=e:GetHandler() and c:IsType(TYPE_SYNCHRO) end)
 e1:SetValue(aux.tgoval)
 c:RegisterEffect(e1)
 local e2=Effect.CreateEffect(c)
 e2:SetCategory(CATEGORY_TODECK)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetCountLimit(1,id)
 e2:SetCondition(s.tdcon)
 e2:SetTarget(s.tdtg)
 e2:SetOperation(s.tdop)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetCategory(CATEGORY_ATKCHANGE)
 e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e3:SetRange(LOCATION_MZONE)
 e3:SetCountLimit(1,{id,1})
 e3:SetCondition(s.atkcon)
 e3:SetOperation(s.atkop)
 c:RegisterEffect(e3)
end
function s.matfilter(c,sc)
 return c:IsType(TYPE_SYNCHRO,sc,SUMMON_TYPE_SYNCHRO) and c:IsRace(RACE_CYBERSE,sc,SUMMON_TYPE_SYNCHRO)
end
function s.tdcon(e)
 local c=e:GetHandler()
 return c:IsSummonType(SUMMON_TYPE_SYNCHRO) and c:GetMaterial():IsExists(s.matfilter,1,nil,c)
end
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_ONFIELD)
end
function s.tdop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil)
 if #g>0 then Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end
end
function s.battler(tp)
 local a,d=Duel.GetAttacker(),Duel.GetAttackTarget()
 if not a or not d then return nil end
 if a:IsControler(tp) and d:IsControler(1-tp) and a:IsType(TYPE_SYNCHRO) then return a end
 if d:IsControler(tp) and a:IsControler(1-tp) and d:IsType(TYPE_SYNCHRO) then return d end
end
function s.atkcon(e,tp)
 return s.battler(tp)~=nil
end
function s.atkop(e,tp)
 local tc=s.battler(tp)
 if not tc or not tc:IsRelateToBattle() or not tc:IsFaceup() then return end
 local e1=Effect.CreateEffect(e:GetHandler())
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(1400)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END)
 tc:RegisterEffect(e1)
end

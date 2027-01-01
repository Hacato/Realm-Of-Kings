--Fancy HERO Callera
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000396,aux.FilterBoolFunction(Card.IsSetCard,0x9008))
 Fusion.AddContactProc(c,s.contactfil,s.contactop,s.splimit)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 e:SetRange(LOCATION_MZONE)
 e:SetCode(EFFECT_ADD_RACE)
 e:SetValue(RACE_WARRIOR)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetType(EFFECT_TYPE_IGNITION)
 e2:SetRange(LOCATION_MZONE)
 e2:SetCountLimit(1)
 e2:SetCost(s.cost)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
end
s.listed_names={800000396}
s.listed_series={0x9008}
function s.contactfil(tp)
 return Duel.GetMatchingGroup(Card.IsAbleToGraveAsCost,tp,LOCATION_MZONE,0,nil)
end
function s.splimit(e,se,sp,st) return not e:GetHandler():IsLocation(LOCATION_EXTRA) end
function s.contactop(g,tp,c)
 local mg=g:Filter(function(tc) return not tc:IsCode(800000396) end,nil)
 if #mg==0 then mg=g end
 if #mg>1 then Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP);mg=mg:Select(tp,1,1,nil) end
 local tc=mg:GetFirst()
 local atk=tc:IsFaceup() and math.max(0,tc:GetAttack()) or math.max(0,tc:GetBaseAttack())
 Duel.ConfirmCards(1-tp,g)
 Duel.SendtoGrave(g,REASON_COST|REASON_MATERIAL)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_UPDATE_ATTACK)
 e1:SetValue(math.floor(atk/2))
 e1:SetReset(RESET_EVENT|RESETS_STANDARD&~RESET_TOFIELD)
 c:RegisterEffect(e1)
end
function s.filter(c)
 return c:IsSetCard(0x9008) and c:IsAbleToDeckAsCost() and c:IsType(TYPE_EFFECT)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil):GetFirst()
 e:SetLabel(tc:GetOriginalCodeRule())
 Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.op(e,tp)
 local c=e:GetHandler()
 if c:IsRelateToEffect(e) and c:IsFaceup() then c:CopyEffect(e:GetLabel(),RESETS_STANDARD_PHASE_END,1) end
end

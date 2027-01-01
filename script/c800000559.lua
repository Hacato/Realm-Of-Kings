-- Infinite Track Wyrm Draco [RR]
Duel.LoadScript("rook_maximum5.lua")
local s,id=GetID()
local M=ROKMaximum5
s.MaximumSide="Right"
s.listed_series={0x1568}
function s.initial_effect(c)
 M.common(c,true)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e:SetProperty(EFFECT_FLAG_DELAY)
 e:SetCode(EVENT_DESTROYED)
 e:SetRange(LOCATION_HAND|LOCATION_GRAVE)
 e:SetCountLimit(1,id)
 e:SetCondition(s.con)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
end
function s.df(c,tp) return c:IsPreviousLocation(LOCATION_FZONE) and c:IsPreviousControler(tp) and c:IsReason(REASON_EFFECT) end
function s.con(e,tp,eg)
 return not M.inmode(e:GetHandler()) and eg:IsExists(s.df,1,nil,tp) and not Duel.IsExistingMatchingCard(M.member,tp,LOCATION_MZONE,0,1,nil)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,e:GetHandler():GetLocation())
end
function s.op(e,tp)
 local c=e:GetHandler()
 if not c:IsRelateToEffect(e) then return end
 local gy=c:IsLocation(LOCATION_GRAVE)
 if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 and gy then
  local e1=Effect.CreateEffect(c)
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
  e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
  e1:SetValue(LOCATION_REMOVED)
  e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
  c:RegisterEffect(e1)
 end
end

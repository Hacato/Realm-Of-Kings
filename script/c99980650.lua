--HN CFW Trick
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Xyz.AddProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x998),4,2)
 local e=Effect.CreateEffect(c)
 e:SetDescription(aux.Stringid(id,0))
 e:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
 e:SetType(EFFECT_TYPE_IGNITION)
 e:SetRange(LOCATION_MZONE)
 e:SetCountLimit(1)
 e:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e,false,REGISTER_FLAG_DETACH_XMAT)
 local m=Effect.CreateEffect(c)
 m:SetType(EFFECT_TYPE_SINGLE)
 m:SetCode(EFFECT_MATERIAL_CHECK)
 m:SetValue(function(e,c) e:SetLabel(c:GetMaterial():IsExists(Card.IsCode,1,nil,99980250) and 1 or 0) end)
 c:RegisterEffect(m)
 local b=Effect.CreateEffect(c)
 b:SetType(EFFECT_TYPE_SINGLE)
 b:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
 b:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
 b:SetRange(LOCATION_MZONE)
 b:SetCondition(function(e) return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) and m:GetLabel()==1 end)
 b:SetValue(1)
 c:RegisterEffect(b)
 local r=Effect.CreateEffect(c)
 r:SetDescription(aux.Stringid(id,1))
 r:SetCategory(CATEGORY_SPECIAL_SUMMON)
 r:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 r:SetCode(EVENT_DESTROYED)
 r:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
 r:SetRange(LOCATION_MZONE)
 r:SetCondition(function(e,tp,eg) return m:GetLabel()==1 and e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) and eg:IsExists(s.bat,1,nil,tp,e) end)
 r:SetCost(s.rcost)
 r:SetTarget(s.rtg)
 r:SetOperation(s.rop)
 c:RegisterEffect(r)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
 c:RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.filter(c) return c:IsFaceup() and c:IsAbleToDeck() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return false end
 if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) and Duel.IsExistingTarget(s.filter,tp,0,LOCATION_MZONE,1,nil) and Duel.IsPlayerCanDraw(tp,1) and Duel.IsPlayerCanDraw(1-tp,1) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 g:Merge(Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_MZONE,1,1,nil))
 Duel.SetOperationInfo(0,CATEGORY_TODECK,g,2,0,0)
end
function s.op(e,tp)
 local g=Duel.GetTargetCards(e)
 if #g~=2 then return end
 if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)==2 then
  Duel.BreakEffect()
  Duel.Draw(tp,1,REASON_EFFECT)
  Duel.Draw(1-tp,1,REASON_EFFECT)
 end
end
function s.bat(c,tp,e)
 local rc=c:GetReasonCard()
 return c:IsReason(REASON_BATTLE) and c:IsLocation(LOCATION_GRAVE) and rc and rc:IsControler(tp) and rc:IsSetCard(0x998) and rc:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.cpu(c) return c:IsMonster() and c:IsSetCard(0x1998) and c:IsAbleToGraveAsCost() end
function s.rcost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.cpu,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
 Duel.SendtoGrave(Duel.SelectMatchingCard(tp,s.cpu,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil),REASON_COST)
end
function s.rtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 or Duel.IsExistingMatchingCard(s.cpu,tp,LOCATION_MZONE,0,1,nil) end
 local bc=eg:Filter(s.bat,nil,tp,e):GetFirst()
 if bc then e:SetLabelObject(bc) end
end
function s.rop(e,tp)
 local tc=e:GetLabelObject()
 if tc and tc:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) end
end

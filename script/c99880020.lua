-- KNSB Arc Priest Aqua
local s,id=GetID()
Duel.LoadScript('rok-knsb.lua')
local k=ROK_KNSB
function s.initial_effect(c)
 k.init(c)
 local a=Effect.CreateEffect(c)
 a:SetType(EFFECT_TYPE_FIELD)
 a:SetCode(EFFECT_SPSUMMON_PROC)
 a:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 a:SetRange(LOCATION_HAND)
 a:SetCountLimit(1,id)
 a:SetCondition(function(e,c) if c==nil then return true end local p=c:GetControler() return Duel.GetLocationCount(p,LOCATION_MZONE)>0 and Duel.GetFlagEffect(p,k.SENT)>0 end)
 c:RegisterEffect(a)
 local b=Effect.CreateEffect(c)
 b:SetDescription(aux.Stringid(id,0))
 b:SetType(EFFECT_TYPE_FIELD)
 b:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
 b:SetRange(LOCATION_MZONE)
 b:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
 b:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,k.SET))
 c:RegisterEffect(b)
 local d=Effect.CreateEffect(c)
 d:SetDescription(aux.Stringid(id,1))
 d:SetType(EFFECT_TYPE_IGNITION)
 d:SetRange(LOCATION_MZONE)
 d:SetProperty(EFFECT_FLAG_CARD_TARGET)
 d:SetCategory(CATEGORY_SPECIAL_SUMMON)
 d:SetCountLimit(1)
 d:SetTarget(s.tg)
 d:SetOperation(s.op)
 c:RegisterEffect(d)
 local r=Effect.CreateEffect(c)
 r:SetDescription(aux.Stringid(id,2))
 r:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
 r:SetCode(EVENT_RECOVER)
 r:SetRange(LOCATION_MZONE)
 r:SetProperty(EFFECT_FLAG_DELAY)
 r:SetCategory(CATEGORY_DRAW)
 r:SetCondition(function(e,tp,eg,ep,ev) return ep==tp and ev>0 end)
 r:SetOperation(s.draw)
 c:RegisterEffect(r)
end
function s.f(c,e,tp) return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.f(chkc,e,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.f,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
 local g=Duel.SelectTarget(tp,s.f,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
 if Duel.IsExistingMatchingCard(function(c) return c:IsSetCard(k.SET) and c:IsMonster() end,tp,LOCATION_GRAVE,0,1,nil) then Duel.SetChainLimit(function(e,rp,p) return rp==p end) end
end
function s.op(e,tp)
 local tc=Duel.GetFirstTarget()
 if tc and tc:IsRelateToEffect(e) then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP) end
end
function s.draw(e,tp)
 if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
 local g=Duel.GetOperatedGroup()
 if g:IsExists(function(c) return not c:IsMonster() or not c:IsSetCard(k.SET) end,1,nil) then
  local c=e:GetHandler()
  Duel.ConfirmCards(1-tp,g)
  if c:IsFaceup() and c:IsRelateToEffect(e) then
   local f=Effect.CreateEffect(c)
   f:SetType(EFFECT_TYPE_SINGLE)
   f:SetCode(EFFECT_DISABLE)
   f:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
   c:RegisterEffect(f)
   local f2=f:Clone()
   f2:SetCode(EFFECT_DISABLE_EFFECT)
   c:RegisterEffect(f2)
  end
 end
end

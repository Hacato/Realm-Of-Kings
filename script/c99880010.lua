-- KNSB Adventurer Kazuma
local s,id=GetID()
Duel.LoadScript('rok-knsb.lua')
local k=ROK_KNSB
function s.initial_effect(c)
 k.init(c)
 local a=Effect.CreateEffect(c)
 a:SetDescription(aux.Stringid(id,0))
 a:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 a:SetCode(EVENT_SUMMON_SUCCESS)
 a:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
 a:SetCountLimit(1,id)
 a:SetOperation(s.op)
 c:RegisterEffect(a)
 local b=Effect.CreateEffect(c)
 b:SetDescription(aux.Stringid(id,1))
 b:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
 b:SetCode(EVENT_TO_HAND)
 b:SetRange(LOCATION_MZONE)
 b:SetProperty(EFFECT_FLAG_DELAY)
 b:SetCategory(CATEGORY_HANDES+CATEGORY_DRAW)
 b:SetCountLimit(1,{id,1})
 b:SetCondition(s.dcon)
 b:SetTarget(s.dtg)
 b:SetOperation(s.dop)
 c:RegisterEffect(b)
 local mark=Effect.CreateEffect(c)
 mark:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 mark:SetCode(EVENT_SUMMON_SUCCESS)
 mark:SetOperation(function(e) e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1) end)
 c:RegisterEffect(mark)
 local mark2=mark:Clone()
 mark2:SetCode(EVENT_SPSUMMON_SUCCESS)
 c:RegisterEffect(mark2)
 local mark3=mark:Clone()
 mark3:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
 c:RegisterEffect(mark3)
 local d=Effect.CreateEffect(c)
 d:SetDescription(aux.Stringid(id,2))
 d:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
 d:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 d:SetCode(EVENT_TO_GRAVE)
 d:SetProperty(EFFECT_FLAG_DELAY)
 d:SetCountLimit(1,{id,2})
 d:SetTarget(s.stg)
 d:SetOperation(s.sop)
 c:RegisterEffect(d)
end
function s.op(e,tp)
 local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
 if #g==0 then return end
 local n=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
 if n==0 then return end
 if Duel.Draw(tp,n,REASON_EFFECT)==0 then return end
 local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
 if ft<=0 then return end
 local sg=Duel.GetMatchingGroup(function(c) return k.sp(c,e,tp) and not c:IsCode(id) end,tp,LOCATION_HAND,0,nil)
 if #sg==0 or not Duel.SelectYesNo(tp,aux.Stringid(id,0)) then return end
 local rg=aux.SelectUnselectGroup(sg,e,tp,1,math.min(ft,#sg),aux.dncheck,1,tp,HINTMSG_SPSUMMON)
 if #rg>0 then Duel.SpecialSummon(rg,0,tp,tp,false,false,POS_FACEUP) end
end
function s.dis(c,tp) return c:IsControler(tp) and c:IsLocation(LOCATION_HAND) and not c:IsSetCard(k.SET) and c:IsDiscardable(REASON_EFFECT) end
function s.dcon(e,tp,eg) return e:GetHandler():GetFlagEffect(id)>0 and eg:IsExists(s.dis,1,nil,tp) end
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=eg:Filter(s.dis,nil,tp)
 if chk==0 then return #g>0 and Duel.IsPlayerCanDraw(tp,2) end
 g:KeepAlive()
 e:SetLabelObject(g)
 Duel.SetOperationInfo(0,CATEGORY_HANDES,g,#g,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
function s.dop(e,tp)
 local g=e:GetLabelObject()
 if not g then return end
 local sg=g:Filter(s.dis,nil,tp)
 local n=#g
 if #sg==n and n>0 and Duel.SendtoGrave(sg,REASON_EFFECT+REASON_DISCARD)==n then Duel.Draw(tp,2,REASON_EFFECT) end
 g:DeleteGroup()
end
function s.filter(c) return k.search(c) and c:IsMonster() and not c:IsCode(id) end
function s.stg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.sop(e,tp)
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
 local tc=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
 if not tc or Duel.SendtoHand(tc,nil,REASON_EFFECT)==0 then return end
 Duel.ConfirmCards(1-tp,tc)
 local f=Effect.CreateEffect(e:GetHandler())
 f:SetDescription(aux.Stringid(id,3))
 f:SetType(EFFECT_TYPE_FIELD)
 f:SetCode(EFFECT_SPSUMMON_PROC)
 f:SetProperty(EFFECT_FLAG_UNCOPYABLE)
 f:SetRange(LOCATION_HAND)
 f:SetCondition(function(e,c) if c==nil then return true end local p=c:GetControler() return Duel.GetLocationCount(p,LOCATION_MZONE)>0 and Duel.GetFieldGroupCount(p,0,LOCATION_MZONE)>Duel.GetFieldGroupCount(p,LOCATION_MZONE,0) end)
 f:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
 tc:RegisterEffect(f)
end
